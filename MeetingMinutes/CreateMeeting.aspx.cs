using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Security.Cryptography;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class MeetingMinutes_CreateMeeting : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthHelper.RequireAuth(this);
        if (!IsPostBack)
        {
            txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            PopulateDropdowns();
        }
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
 ddlDept.Items.Insert(0, new ListItem("-- Select --",""));

        DataTable users = DatabaseHelper.ExecuteDataTable(
            "SELECT UserID, FullName FROM Users WHERE IsActive=1 ORDER BY FullName");

        ddlOrganizer.DataSource = users; ddlOrganizer.DataTextField = "FullName"; ddlOrganizer.DataValueField = "UserID";
        ddlOrganizer.DataBind(); ddlOrganizer.Items.Insert(0, new ListItem("-- Select --",""));
        string uid = Session["UserID"] != null ? Session["UserID"].ToString() : "";
        if (ddlOrganizer.Items.FindByValue(uid) != null) ddlOrganizer.SelectedValue = uid;

        DataTable projects = DatabaseHelper.ExecuteDataTable(
    "SELECT ProjectID, ProjectTitle FROM Projects WHERE IsActive=1 ORDER BY ProjectTitle");
        ddlProject.DataSource = projects;
        ddlProject.DataTextField = "ProjectTitle";
        ddlProject.DataValueField = "ProjectID";
        ddlProject.DataBind(); ddlProject.Items.Insert(0, new ListItem("-- None --",""));

        // Attendees checkboxes
        cblAttendees.DataSource = users;
        cblAttendees.DataTextField = "FullName";
        cblAttendees.DataValueField = "UserID";
        cblAttendees.DataBind();

        // Assignee options for action items
        System.Text.StringBuilder sb = new System.Text.StringBuilder();
        sb.Append("<option value=''>-- Assign To --</option>");
        foreach (DataRow r in users.Rows)
            sb.AppendFormat("<option value='{0}'>{1}</option>", r["UserID"], r["FullName"]);
        litAssigneeOptions.Text = sb.ToString();
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            string mtgNum = DatabaseHelper.GetNextSequence("MM");
            int stageId = 33;
            int userId = Session["UserID"] != null
      ? Convert.ToInt32(Session["UserID"])
      : 0;
            string sql = @"INSERT INTO Meetings 
(MeetingNumber, MeetingTitle, MeetingDate,DepartmentName, ProjectID, Agenda, Summary,
 OrganizedBy, CreatedBy, CurrentStageID, IsActive, CreatedOn, ModifiedOn)
VALUES 
(@Num, @Title, @Date,@dept, @ProjID, @Agenda, @Notes,
 @OrgID, @CreatedBy, @StageID, 1, GETDATE(), GETDATE());

SELECT SCOPE_IDENTITY();";

            var p = new List<System.Data.SqlClient.SqlParameter>
{
    DatabaseHelper.Param("@Num", mtgNum),
    DatabaseHelper.Param("@Title", txtTitle.Text.Trim()),
    DatabaseHelper.Param("@Date", DateTime.Parse(txtDate.Text)),
    DatabaseHelper.Param("@Dept", ddlDept.SelectedValue),
    DatabaseHelper.NullableParam("@ProjID", ddlProject.SelectedValue),
    DatabaseHelper.Param("@Agenda", txtAgenda.Text.Trim()),
    DatabaseHelper.Param("@Notes", txtNotes.Text.Trim()),
    DatabaseHelper.NullableParam("@OrgID", ddlOrganizer.SelectedValue),
    DatabaseHelper.Param("@CreatedBy", userId),
    DatabaseHelper.Param("@StageID", stageId)
};
            int meetingId = DatabaseHelper.InsertAndGetId(sql, p);

            // Attendees
            foreach (ListItem item in cblAttendees.Items)
            {
                if (item.Selected)
                {
                    var attendeeParams = new List<System.Data.SqlClient.SqlParameter>();

                    attendeeParams.Add(DatabaseHelper.Param("@mid", meetingId));
                    attendeeParams.Add(DatabaseHelper.Param("@uid", int.Parse(item.Value)));

                    DatabaseHelper.ExecuteNonQuery(
                        "INSERT INTO MeetingAttendees (MeetingID, UserID) VALUES (@mid, @uid)",
                        attendeeParams);
                }
            }
            
            // Action Items from JSON
            if (!string.IsNullOrEmpty(hdnActionItems.Value) && hdnActionItems.Value != "[]")
            {
                var serializer = new JavaScriptSerializer();
                var items = serializer.Deserialize<List<Dictionary<string,string>>>(hdnActionItems.Value);
                foreach (var item in items)
                {
                    if (string.IsNullOrEmpty(item["title"])) continue;

                    string aiSql = @"
INSERT INTO MeetingActionItems
(
    MeetingID,
    ActionDescription,
    AssignedTo,
    DueDate,
    Status,
    CreatedOn
)
VALUES
(
    @mid,
    @title,
    @assignee,
    @due,
    'Pending',
    GETDATE()
)";

                    var actionParams = new List<System.Data.SqlClient.SqlParameter>();

                    actionParams.Add(DatabaseHelper.Param("@mid", meetingId));
                    actionParams.Add(DatabaseHelper.Param("@title", item["title"]));
                    actionParams.Add(DatabaseHelper.NullableParam("@assignee",
                        item.ContainsKey("assignee") ? item["assignee"] : ""));
                    actionParams.Add(DatabaseHelper.NullableParam("@due",
                        item.ContainsKey("due") ? item["due"] : ""));

                    DatabaseHelper.ExecuteNonQuery(aiSql, actionParams);
                }
            }
            AuditHelper.Log(meetingId, "Meeting", "Created", userId, null, null, null);

            Response.Redirect("MeetingDetail.aspx?id=" + meetingId);
        }
        catch (Exception ex)
        {
            pnlError.Visible = true;
            litError.Text = "Error: " + ex.Message;
        }
    }
}
