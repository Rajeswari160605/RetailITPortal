using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace RetailITPortal.App_Code
{
    public static class WorkItemNumberHelper
    {
        public static WorkItemNumberResult Generate(string workItemType)
        {
            SqlConnection conn = DatabaseHelper.GetConnection();

            conn.Open();

            SqlTransaction tran = conn.BeginTransaction();

            try
            {
                string sql = @"
SELECT NextSequence
FROM WorkItemSequences
WHERE WorkItemType=@WorkItemType";

                SqlCommand cmd =
                    new SqlCommand(sql, conn, tran);

                cmd.Parameters.AddWithValue(
                    "@WorkItemType",
                    workItemType);

                int sequence =
                    Convert.ToInt32(cmd.ExecuteScalar());

                string prefix = "";

                switch (workItemType)
                {
                    case "Task":
                        prefix = "Task-";
                        break;

                    case "Bug":
                        prefix = "Bug-";
                        break;

                    case "Issue":
                        prefix = "Issue-";
                        break;

                    case "Enhancement":
                        prefix = "Enh-";
                        break;

                    default:
                        prefix = "Task-";
                        break;
                }

                SqlCommand update =
                    new SqlCommand(
        @"UPDATE WorkItemSequences
SET NextSequence=NextSequence+1
WHERE WorkItemType=@WorkItemType",
        conn,
        tran);

                update.Parameters.AddWithValue(
                    "@WorkItemType",
                    workItemType);

                update.ExecuteNonQuery();

                tran.Commit();

                return new WorkItemNumberResult
                {
                    Number = prefix + sequence,
                    Sequence = sequence
                };
            }
            catch
            {
                tran.Rollback();
                throw;
            }
            finally
            {
                conn.Close();
            }
        }
    }
}