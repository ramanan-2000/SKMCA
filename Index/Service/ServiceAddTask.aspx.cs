using System;
using System.Collections.Generic;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;
using System.Web.UI.HtmlControls;
using System.IO;
using System.Text;
using System.Net;
using System.Configuration;
using System.Data.SqlClient;
using ClientsideEncryption;

public partial class RequestNew_Service_ServiceAddTask : System.Web.UI.Page
{
    public static string process { get; set; }
    protected void Page_Load(object sender, EventArgs e)
    {
        FromWebMobile();
    }
    public DataSet GetPendingTasks()
    {
        string PorterID = string.IsNullOrEmpty(Request.QueryString["PORTERID"]) ? "" : Request.QueryString["PORTERID"].ToString(),
            SubPorterID = string.IsNullOrEmpty(Request.QueryString["SUBPORTERID"]) ? "" : Request.QueryString["SUBPORTERID"].ToString(),
           MultiPorter = Request.QueryString["MULTIPORTER"] == "1" ? "1" : "0";

        DataSet dt = new DataSet();
        SqlConnection Con = new SqlConnection(ConfigurationManager.ConnectionStrings["cineConn"].ToString());
        SqlCommand cmd = new SqlCommand("SP_PENDINGTASK_ADDTASKS", Con);
        cmd.CommandTimeout = 1000;
        cmd.Parameters.AddWithValue("@PORTERID", PorterID);
        cmd.Parameters.AddWithValue("@SUBPORTERID", SubPorterID);
        cmd.Parameters.AddWithValue("@MULTIPORTER", MultiPorter);
        SqlDataAdapter adpt = new SqlDataAdapter(cmd);
        cmd.CommandType = CommandType.StoredProcedure;
        try
        {
            Con.Open();
            adpt.Fill(dt);
        }
        catch (Exception ex)
        {


        }
        finally
        {
            if (Con.State == ConnectionState.Open)
                Con.Close();
        }
        return dt;

    }

    public DataSet AddTasks()
    {
        string PorterID = string.IsNullOrEmpty(Request.QueryString["PORTERID"]) ? "" : Request.QueryString["PORTERID"].ToString(),
               SubPorterID = string.IsNullOrEmpty(Request.QueryString["SUBPORTERID"]) ? "" : Request.QueryString["SUBPORTERID"].ToString(),
               RequestIDs = string.IsNullOrEmpty(Request.QueryString["REQUESTIDS"]) ? "" : Request.QueryString["REQUESTIDS"].ToString(),
               UserID = string.IsNullOrEmpty(Request.QueryString["USERID"]) ? "" : Request.QueryString["USERID"].ToString();

        int MultiPorter = 0;
        int.TryParse(Request.QueryString["MULTIPORTER"], out MultiPorter);

        if (MultiPorter != 1)
            MultiPorter = 0;

        DataSet dt = new DataSet();
        SqlConnection Con = new SqlConnection(ConfigurationManager.ConnectionStrings["cineConn"].ToString());
        SqlCommand cmd = new SqlCommand("SP_ADDTASKS", Con);
        cmd.CommandTimeout = 1000;

        cmd.Parameters.AddWithValue("@PORTERID", PorterID);
        cmd.Parameters.AddWithValue("@SUBPORTERID", SubPorterID);
        cmd.Parameters.AddWithValue("@REQUESTIDS", RequestIDs);
        cmd.Parameters.AddWithValue("@USERID", UserID);
        cmd.Parameters.AddWithValue("@MULTIPORTER", MultiPorter);

        SqlDataAdapter adpt = new SqlDataAdapter(cmd);
        cmd.CommandType = CommandType.StoredProcedure;

        try
        {
            Con.Open();
            adpt.Fill(dt);
        }
        catch (Exception ex)
        {
            DataAccess.InsertError(ex.Message.ToString(), "SP_ADDTASKS");
        }
        finally
        {
            if (Con.State == ConnectionState.Open)
                Con.Close();
        }

        return dt;
    }



    private DataTable generate()
    {
        DataColumn column;
        DataRow row;
        var table = new DataTable() { TableName = "OptionAdd" };
        column = new DataColumn();
        column.DataType = System.Type.GetType("System.String");
        column.ColumnName = "RESULT";
        table.Columns.Add(column);
        return table;
    }

    public DataSet getLogs()
    {
        string RequestIDs = string.IsNullOrEmpty(Request.QueryString["REQUESTID"]) ? "" : Request.QueryString["REQUESTID"].ToString();
        RequestIDs = AESEncrytDecry.DecryptStringAES(RequestIDs.Trim());
        DataSet dt = new DataSet();
        SqlConnection Con = new SqlConnection(ConfigurationManager.ConnectionStrings["cineConn"].ToString());
        SqlCommand cmd = new SqlCommand("SP_GETREQUESTLOG", Con);
        cmd.CommandTimeout = 1000;
        cmd.Parameters.AddWithValue("@REQUESTID", RequestIDs);
        SqlDataAdapter adpt = new SqlDataAdapter(cmd);
        cmd.CommandType = CommandType.StoredProcedure;
        try
        {
            Con.Open();
            adpt.Fill(dt);
        }
        catch (Exception ex)
        {
            DataAccess.InsertError(ex.Message.ToString(), "SP_GETREQUESTLOG");

        }
        finally
        {
            if (Con.State == ConnectionState.Open)
                Con.Close();
        }
        return dt;

    }


    public DataSet getCompleteLogs()
    {
        string RequestIDs = string.IsNullOrEmpty(Request.QueryString["REQUESTID"]) ? "" : Request.QueryString["REQUESTID"].ToString();
        RequestIDs = AESEncrytDecry.DecryptStringAES(RequestIDs.Trim());
        DataSet dt = new DataSet();
        SqlConnection Con = new SqlConnection(ConfigurationManager.ConnectionStrings["cineConn"].ToString());
        SqlCommand cmd = new SqlCommand("SP_GETCOMPLETEREMARKS", Con);
        cmd.CommandTimeout = 1000;
        cmd.Parameters.AddWithValue("@REQUESTID", RequestIDs);
        SqlDataAdapter adpt = new SqlDataAdapter(cmd);
        cmd.CommandType = CommandType.StoredProcedure;
        try
        {
            Con.Open();
            adpt.Fill(dt);
        }
        catch (Exception ex)
        {
            DataAccess.InsertError(ex.Message.ToString(), "SP_GETCOMPLETEREMARKS");

        }
        finally
        {
            if (Con.State == ConnectionState.Open)
                Con.Close();
        }
        return dt;

    }
    public void FromWebMobile()
    {
        DataSet data = new DataSet();
        process = ((!string.IsNullOrEmpty(Request.QueryString["Process"])) ? Request.QueryString["Process"].ToString().ToUpper() : "");
        switch (process)
        {
            case "PENDINGTASKS":
                data = GetPendingTasks();
                break;

            case "ASSIGNTASKS":
                data = AddTasks();
                break;


            case "GETLOGS":
                data = getLogs();
                break;


            case "GETCOMPLETELOGS":
                data = getCompleteLogs();
                break;

        }
        //data = getRecords();
        JavaScriptSerializer serializer = new JavaScriptSerializer() { MaxJsonLength = int.MaxValue };
        List<Dictionary<string, object>> rows = new List<Dictionary<string, object>>();
        Dictionary<string, object> row;

        foreach (DataTable table in data.Tables)
        {
            if (table.Rows.Count > 0)
            {
                foreach (DataRow dr in table.Rows)
                {
                    row = new Dictionary<string, object>();
                    foreach (DataColumn col in table.Columns)
                    {
                        row.Add(col.ColumnName, dr[col]);
                    }
                    rows.Add(row);
                }
            }
        }
        Response.Write(serializer.Serialize(rows));
    }

}