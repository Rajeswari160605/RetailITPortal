using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
public partial class Discussions_CreateDiscussion : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack) PopulateDropdowns();
    }

    private void PopulateDropdowns()
    {
        
DataTable depts = DatabaseHelper.ExecuteDataTable(
    @"SELECT DISTINCT DepartmentName
      FROM Departments
      ORDER BY DepartmentName");

        ddlDept.DataSource = depts;

        ddlDept.DataTextField = "DepartmentName";

        ddlDept.DataValueField = "DepartmentName";

        ddlDept.DataBind();

        ddlDept.Items.Insert(0,
            new ListItem("-- Select --", ""));


        DataTable projects = DatabaseHelper.ExecuteDataTable("SELECT ProjectID,ProjectTitle  FROM Projects WHERE IsActive=1 ORDER BY ProjectTitle");
        ddlProject.DataSource = projects; ddlProject.DataTextField = "ProjectTitle"; ddlProject.DataValueField = "ProjectID";
        ddlProject.DataBind(); ddlProject.Items.Insert(0, new ListItem("-- None --", ""));

        DataTable crs = DatabaseHelper.ExecuteDataTable("SELECT CRID, CRNumber+' - '+SUBSTRING(CRTitle,1,40) AS CRTitle FROM ChangeRequests ORDER BY CreatedOn DESC");
        ddlCR.DataSource = crs; ddlCR.DataTextField = "CRTitle"; ddlCR.DataValueField = "CRID";
        ddlCR.DataBind(); ddlCR.Items.Insert(0, new ListItem("-- None --", ""));

        DataTable users = DatabaseHelper.ExecuteDataTable("SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName");
        cblParticipants.DataSource = users; cblParticipants.DataTextField = "FullName"; cblParticipants.DataValueField = "UserID";
        cblParticipants.DataBind();
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            string discNum = DatabaseHelper.GetNextSequence("DISC");
            int stageId = 38;
            int userId = AuthHelper.GetUserId();
            string sql = @"INSERT INTO Discussions
(
    DiscNumber,
    DiscTitle,
    Description,
    Category,
    ProjectID,
    CRID,
    CreatedBy,
    WorkflowTypeID,
    CurrentStageID,
    IsActive,
    CreatedOn,
    ModifiedOn
)
VALUES
(
    @Num,
    @Title,
    @Desc,
    @Priority,
    @ProjID,
    @CRID,
    @CreatedBy,
    4,
    @StageID,
    1,
    GETDATE(),
    GETDATE()
);

SELECT SCOPE_IDENTITY();";

            var p = new List<System.Data.SqlClient.SqlParameter>
{
    DatabaseHelper.Param("@Num", discNum),
    DatabaseHelper.Param("@Title", txtTitle.Text.Trim()),
    DatabaseHelper.Param("@Desc", txtDescription.Text.Trim()),
    DatabaseHelper.Param("@Priority", ddlPriority.SelectedValue),
   
    DatabaseHelper.NullableParam("@ProjID", ddlProject.SelectedValue),
    DatabaseHelper.NullableParam("@CRID", ddlCR.SelectedValue),


    DatabaseHelper.Param("@StageID", stageId),
    DatabaseHelper.Param("@CreatedBy", userId)
};

            int discId = DatabaseHelper.InsertAndGetId(sql, p);

            // ================= SAVE PARTICIPANTS =================

            foreach (ListItem item in cblParticipants.Items)
            {
                if (item.Selected)
                {
                    // Save participant
                    DatabaseHelper.ExecuteNonQuery(
                        @"INSERT INTO DiscussionParticipants
            (
                DiscussionID,
                UserID,
                AddedOn
            )
            VALUES
            (
                @DiscussionID,
                @UserID,
                GETDATE()
            )",
                        new List<System.Data.SqlClient.SqlParameter>
                        {
                DatabaseHelper.Param("@DiscussionID", discId),
                DatabaseHelper.Param("@UserID", item.Value)
                        });

                    // Notify participant
                    int participantId = Convert.ToInt32(item.Value);

                    // Don't notify the creator
                    if (participantId != userId)
                    {
                        NotificationHelper.Create(
                            participantId,
                            "New Discussion",
                            "You have been added to discussion: " +
                            txtTitle.Text.Trim(),
                            "Discussion",
                            discId);
                    }
                }
            }

            // Audit
            AuditHelper.Log(
                userId,
                "CREATE",
                "Discussion",
                discId,
                null,
                "Created " + discNum,
                null
            );

            Response.Redirect("DiscussionDetail.aspx?id=" + discId);
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;
            litError.Text = "Error: " + ex.Message;
        }
    }
}

