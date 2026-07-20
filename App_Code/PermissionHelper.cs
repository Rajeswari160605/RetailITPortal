using System;
using System.Collections.Generic;
using System.Data.SqlClient;

namespace RetailITPortal.App_Code
{
    public static class PermissionHelper
    {
        /// <summary>
        /// Returns true if the user can access the discussion.
        /// </summary>
        public static bool CanAccessDiscussion(int discussionId, int userId)
        {
            // Admin can access everything
            if (userId == 1)
                return true;

            object result = DatabaseHelper.ExecuteScalar(@"
SELECT COUNT(*)
FROM Discussions d
WHERE d.DiscussionID = @DiscussionID
AND
(
    d.CreatedBy = @UserID

    OR

    EXISTS
    (
        SELECT 1
        FROM DiscussionParticipants dp
        WHERE dp.DiscussionID = d.DiscussionID
        AND dp.UserID = @UserID
    )
)",
            new List<SqlParameter>
            {
                DatabaseHelper.Param("@DiscussionID", discussionId),
                DatabaseHelper.Param("@UserID", userId)
            });

            return Convert.ToInt32(result) > 0;
        }
    }
}