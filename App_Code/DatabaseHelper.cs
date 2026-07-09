using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using RetailITPortal.App_Code;

namespace RetailITPortal.App_Code
{
    public static class DatabaseHelper
    {
        private static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["RetailITDB"].ConnectionString; }
        }

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(ConnectionString);
        }

        // ─── Execute Non-Query (INSERT / UPDATE / DELETE) ───────────────────
        public static int ExecuteNonQuery(string sql, List<SqlParameter> parameters = null)
        {
            using (var conn = GetConnection())
            {
                conn.Open();
                using (var cmd = new SqlCommand(sql, conn))
                {
                    cmd.CommandTimeout = 120;
                    if (parameters != null) cmd.Parameters.AddRange(parameters.ToArray());
                    return cmd.ExecuteNonQuery();
                }
            }
        }

        // ─── Execute Scalar ─────────────────────────────────────────────────
        public static object ExecuteScalar(string sql, List<SqlParameter> parameters = null)
        {
            using (var conn = GetConnection())
            {
                conn.Open();
                using (var cmd = new SqlCommand(sql, conn))
                {
                    cmd.CommandTimeout = 60;
                    if (parameters != null) cmd.Parameters.AddRange(parameters.ToArray());
                    return cmd.ExecuteScalar();
                }
            }
        }

        // ─── Execute DataTable ───────────────────────────────────────────────
        public static DataTable ExecuteDataTable(string sql, List<SqlParameter> parameters = null)
        {
            using (var conn = GetConnection())
            {
                conn.Open();
                using (var cmd = new SqlCommand(sql, conn))
                {
                    cmd.CommandTimeout = 60;
                    if (parameters != null) cmd.Parameters.AddRange(parameters.ToArray());
                    using (var da = new SqlDataAdapter(cmd))
                    {
                        var dt = new DataTable();
                        da.Fill(dt);
                        return dt;
                    }
                }
            }
        }

        // ─── Execute DataSet ─────────────────────────────────────────────────
        public static DataSet ExecuteDataSet(string sql, List<SqlParameter> parameters = null)
        {
            using (var conn = GetConnection())
            {
                conn.Open();
                using (var cmd = new SqlCommand(sql, conn))
                {
                    cmd.CommandTimeout = 60;
                    if (parameters != null) cmd.Parameters.AddRange(parameters.ToArray());
                    using (var da = new SqlDataAdapter(cmd))
                    {
                        var ds = new DataSet();
                        da.Fill(ds);
                        return ds;
                    }
                }
            }
        }

        // ─── Execute Stored Procedure ────────────────────────────────────────
        public static DataTable ExecuteStoredProc(string procName, List<SqlParameter> parameters = null)
        {
            using (var conn = GetConnection())
            {
                conn.Open();
                using (var cmd = new SqlCommand(procName, conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = 60;
                    if (parameters != null) cmd.Parameters.AddRange(parameters.ToArray());
                    using (var da = new SqlDataAdapter(cmd))
                    {
                        var dt = new DataTable();
                        da.Fill(dt);
                        return dt;
                    }
                }
            }
        }

        // ─── Insert and Return Identity ──────────────────────────────────────
        public static int InsertAndGetId(string sql, List<SqlParameter> parameters = null)
        {
            sql += "; SELECT SCOPE_IDENTITY();";
            var result = ExecuteScalar(sql, parameters);
            return result != null && result != DBNull.Value ? Convert.ToInt32(result) : 0;
        }

        // ─── Get Next Sequence Number ─────────────────────────────────────────
        public static string GetNextSequence(string counterName)
        {
            using (var conn = GetConnection())
            {
                conn.Open();
                using (var cmd = new SqlCommand("sp_GetNextSequence", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@CounterName", counterName);
                    var outParam = new SqlParameter("@NextNumber", SqlDbType.NVarChar, 50);
                    outParam.Direction = ParameterDirection.Output;
                    cmd.Parameters.Add(outParam);
                    cmd.ExecuteNonQuery();
                    if (outParam.Value != null)
                        return outParam.Value.ToString();
                    else
                        return "";
                }
            }
        }

        // ─── Helpers ─────────────────────────────────────────────────────────
        public static SqlParameter Param(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }
        public static SqlParameter NullableParam(string name, object value)
        {
            return new SqlParameter(name, value == null || value.ToString() == "" ? (object)DBNull.Value : value);
        }
    }
}
