using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace RetailITPortal.App_Code
{
    public static class WorkflowHelper
    {
        // ─── Get stages for a workflow type ─────────────────────────────────
        public static DataTable GetStages(string workflowTypeCode)
        {
            return DatabaseHelper.ExecuteDataTable(@"
                SELECT ws.StageID, ws.StageCode, ws.StageName, ws.StageOrder,
                       ws.StageColor, ws.IsInitial, ws.IsFinal, ws.SLAHours, ws.RequiresNote
                FROM WorkflowStages ws
                JOIN WorkflowTypes  wt ON ws.WorkflowTypeID = wt.WorkflowTypeID
                WHERE wt.TypeCode = @code AND ws.IsActive = 1
                ORDER BY ws.StageOrder",
                new List<SqlParameter> { DatabaseHelper.Param("@code", workflowTypeCode) });
        }

        // ─── Get initial stage ──────────────────────────────────────────────
        public static int GetInitialStage(string workflowTypeCode)
        {
            var result = DatabaseHelper.ExecuteScalar(@"
                SELECT TOP 1 ws.StageID FROM WorkflowStages ws
                JOIN WorkflowTypes wt ON ws.WorkflowTypeID=wt.WorkflowTypeID
                WHERE wt.TypeCode=@code AND ws.IsInitial=1 AND ws.IsActive=1",
                new List<SqlParameter> { DatabaseHelper.Param("@code", workflowTypeCode) });
            return result != null ? Convert.ToInt32(result) : 0;
        }

        // ─── Get allowed next stages (from current) ──────────────────────────
        public static DataTable GetNextStages(int currentStageId, string userRoles)
        {
            // Returns valid transitions from current stage
            return DatabaseHelper.ExecuteDataTable(@"
                SELECT ws.StageID, ws.StageName, ws.StageColor, ws.IsFinal,
                       wt.TransitionLabel
                FROM WorkflowTransitions wt
                JOIN WorkflowStages ws ON wt.ToStageID = ws.StageID
                WHERE wt.FromStageID = @sid AND wt.IsActive = 1
                ORDER BY ws.StageOrder",
                new List<SqlParameter> { DatabaseHelper.Param("@sid", currentStageId) });
        }

        // ─── Move CR to next stage ───────────────────────────────────────────
        public static bool MoveCRStage(
     int crId,
     int toStageId,
     int userId,
     string notes,
     decimal? hours)
        {
            try
            {
                // UPDATE CURRENT STAGE

                DatabaseHelper.ExecuteNonQuery(
                @"UPDATE ChangeRequests
          SET CurrentStageID=@sid,
              ModifiedOn=GETDATE()
          WHERE CRID=@id",

                new List<SqlParameter>
                {
            DatabaseHelper.Param("@sid", toStageId),
            DatabaseHelper.Param("@id", crId)
                });

                // INSERT HISTORY

                DatabaseHelper.ExecuteNonQuery(
     @"INSERT INTO CRStatusHistory
(
    CRID,
    ToStageID,
    ChangedBy,
    ChangeNote,
    ChangedOn,
    TimeSpentHours
)

VALUES
(
    @id,
    @sid,
    @uid,
    @notes,
    GETDATE(),
    @hrs
)",

     new List<SqlParameter>
     {
    DatabaseHelper.Param("@id", crId),
    DatabaseHelper.Param("@sid", toStageId),
    DatabaseHelper.Param("@uid", userId),
    DatabaseHelper.NullableParam("@notes", notes),
    DatabaseHelper.NullableParam("@hrs", hours)
     });
                return true;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }
        // ─── Move Task to next stage ─────────────────────────────────────────
        public static bool MoveTaskStage(int taskId, int toStageId, int changedBy, string note, decimal? hours = null)
        {
            try
            {
                var fromStage = DatabaseHelper.ExecuteScalar(
                    "SELECT CurrentStageID FROM Tasks WHERE TaskID=@id",
                    new List<SqlParameter> { DatabaseHelper.Param("@id", taskId) });

                var isDone = Convert.ToBoolean(DatabaseHelper.ExecuteScalar(
                    "SELECT IsFinal FROM WorkflowStages WHERE StageID=@id",
                    new List<SqlParameter> { DatabaseHelper.Param("@id", toStageId) }));

                DatabaseHelper.ExecuteNonQuery(
                    @"UPDATE Tasks SET CurrentStageID=@to, ModifiedOn=GETDATE(), ModifiedBy=@by,
                      CompletedOn = CASE WHEN @done=1 THEN GETDATE() ELSE CompletedOn END
                      WHERE TaskID=@id",
                    new List<SqlParameter> {
                        DatabaseHelper.Param("@to",   toStageId),
                        DatabaseHelper.Param("@by",   changedBy),
                        DatabaseHelper.Param("@done", isDone),
                        DatabaseHelper.Param("@id",   taskId) });

                DatabaseHelper.ExecuteNonQuery(@"
                    INSERT INTO TaskStatusHistory (TaskID,FromStageID,ToStageID,ChangedBy,ChangeNote,ChangedOn,HoursLogged)
                    VALUES (@tid,@from,@to,@by,@note,GETDATE(),@hrs)",
                    new List<SqlParameter> {
                        DatabaseHelper.Param("@tid",  taskId),
                        DatabaseHelper.NullableParam("@from", fromStage),
                        DatabaseHelper.Param("@to",   toStageId),
                        DatabaseHelper.Param("@by",   changedBy),
                        DatabaseHelper.NullableParam("@note", note),
                        DatabaseHelper.NullableParam("@hrs",  hours) });
                return true;
            }
            catch { return false; }
        }

        // ─── Move Meeting stage ───────────────────────────────────────────────
        public static bool MoveMeetingStage(int meetingId, int toStageId, int changedBy, string note)
        {
            try
            {
                DatabaseHelper.ExecuteNonQuery(
                    "UPDATE Meetings SET CurrentStageID=@to, ModifiedOn=GETDATE() WHERE MeetingID=@id",
                    new List<SqlParameter> {
                        DatabaseHelper.Param("@to", toStageId),
                        DatabaseHelper.Param("@id", meetingId) });
                return true;
            }
            catch { return false; }
        }

        // ─── Move Rollout store stage ────────────────────────────────────────
        public static bool MoveStoreRolloutStage(int trackingId, int toStageId, int changedBy, string note)
        {
            try
            {
                var fromStage = DatabaseHelper.ExecuteScalar(
                    "SELECT CurrentStageID FROM StoreRolloutTracking WHERE TrackingID=@id",
                    new List<SqlParameter> { DatabaseHelper.Param("@id", trackingId) });

                DatabaseHelper.ExecuteNonQuery(
                    "UPDATE StoreRolloutTracking SET CurrentStageID=@to, ModifiedOn=GETDATE(), ModifiedBy=@by WHERE TrackingID=@id",
                    new List<SqlParameter> {
                        DatabaseHelper.Param("@to", toStageId),
                        DatabaseHelper.Param("@by", changedBy),
                        DatabaseHelper.Param("@id", trackingId) });

                DatabaseHelper.ExecuteNonQuery(@"
                    INSERT INTO StoreRolloutHistory (TrackingID,FromStageID,ToStageID,ChangedBy,ChangeNote,ChangedOn)
                    VALUES (@tid,@from,@to,@by,@note,GETDATE())",
                    new List<SqlParameter> {
                        DatabaseHelper.Param("@tid",  trackingId),
                        DatabaseHelper.NullableParam("@from", fromStage),
                        DatabaseHelper.Param("@to",   toStageId),
                        DatabaseHelper.Param("@by",   changedBy),
                        DatabaseHelper.NullableParam("@note", note) });
                return true;
            }
            catch { return false; }
        }

        // ─── Get current stage info ──────────────────────────────────────────
        public static DataRow GetStageInfo(int stageId)
        {
            var dt = DatabaseHelper.ExecuteDataTable(
                "SELECT * FROM WorkflowStages WHERE StageID=@id",
                new List<SqlParameter> { DatabaseHelper.Param("@id", stageId) });
            return dt.Rows.Count > 0 ? dt.Rows[0] : null;
        }

        // ─── Get stage history for entity ────────────────────────────────────
        public static DataTable GetCRHistory(int crId)
        {
            return DatabaseHelper.ExecuteDataTable(@"
                SELECT h.*, u.FullName AS ChangedByName,
                       fs.StageName AS FromStageName, ts.StageName AS ToStageName,
                       ts.StageColor AS ToStageColor
                FROM CRStatusHistory h
                LEFT JOIN WorkflowStages fs ON h.FromStageID = fs.StageID
                JOIN  WorkflowStages ts ON h.ToStageID   = ts.StageID
                JOIN  Users u ON h.ChangedBy = u.UserID
                WHERE h.CRID = @id
                ORDER BY h.ChangedOn",
                new List<SqlParameter> { DatabaseHelper.Param("@id", crId) });
        }

        public static DataTable GetTaskHistory(int taskId)
        {
            return DatabaseHelper.ExecuteDataTable(@"
                SELECT h.*, u.FullName AS ChangedByName,
                       fs.StageName AS FromStageName, ts.StageName AS ToStageName,
                       ts.StageColor AS ToStageColor
                FROM TaskStatusHistory h
                LEFT JOIN WorkflowStages fs ON h.FromStageID = fs.StageID
                JOIN  WorkflowStages ts ON h.ToStageID   = ts.StageID
                JOIN  Users u ON h.ChangedBy = u.UserID
                WHERE h.TaskID = @id
                ORDER BY h.ChangedOn",
                new List<SqlParameter> { DatabaseHelper.Param("@id", taskId) });
        }
    }
}
