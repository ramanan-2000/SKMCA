using System;
using System.Collections.Generic;
using System.Linq;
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

public partial class Service : System.Web.UI.Page
{
    public static string process { get; set; }
    protected void Page_Load(object sender, EventArgs e)
    {
        FromWebMobile();
    }
    public void FromWebMobile()
    {
        DataSet data = new DataSet();
        process = ((!string.IsNullOrEmpty(Request.QueryString["Process"])) ? Request.QueryString["Process"].ToString().ToUpper() : "");
        switch (process)
        {

            case "RESETPASSWORD":
                data = ResetPassword();
                break;
            case "GETUSERROLES":
                data = GetRoles();
                break;

            case "GETROLESWEBUSER":
                data = GetRolesWebUser();
                break;
            case "UPDATELOCATION":
                data = UpdateLocations();
                break;

            case "UPDATEROLE":
                data = UpdateRoleValus();
                break;
            case "SETROLE":
                data = setRoleValus();
                break;
            case "UPDATEUSER":
                data = UpdateUser();
                break;
            case "GETFLOORSLOCATION":
                data = GetFloorsLocations();
                break;
            case "GETSEARCHEDLOCATION":
                data = GetSearchedLocation();
                break;
            case "LOCATIONGROUP":
                data = LocationGroup();
                break;
            case "DEPARTMENTGROUP":
                data = DepartmentGroup();
                break;
            case "GETSEARCHEDLOCATIONGM":
                data = GetSearchedLocationGM();
                break;

            case "UPDATECATEGORY":
                data = SetCategories();
                break;
            case "GETCATEGORY":
                data = GetCategories();
                break;

            case "GETPORTERS":
                data = GetPorters();
                break;

            case "GETPERFORMLOGS":
                data = GetPerformLogs();
                break;

            case "GETUSERS":
                data = GetUsers();
                break;
            case "GETLOCATIONS":
                data = GetLocations();
                break;

            case "UPDATEPORTER":
                data = updatePorters();
                break;
            case "GETPAGESBYROLE":
                data = GetPageByRole();
                break;
            case "SAVEROLE":
                data = SaveRole();
                break;
            case "DELETEROLE":
                data = DeleteRole();
                break;
            case "PORTERMAPPING":
                data = Mapping();
                break;
            case "UPDATEMAILSETTING":
                data = MailSettings();
                break;
            case "PRESET":
                data = PresetOperations();
                break;
            case "DEPARTMENT":
                data = departmentOperation();
                break;
            case "GETDEPTLOCATION":
                data = GetDeptLocation();
                break;
            case "GETDEPTUSER":
                data = GetDeptUser();
                break;
            case "GETDEPTPORTER":
                data = GetDeptPorters();
                break;
            case "UPDATEDEPT":
                data = UpdateDept();
                break;
            case "REMOVELOCATION":
                data = RemoveDept();
                break;
            case "GETDEPTDETAILS":
                data = GetDeptDetails();
                break;
            case "LOGOUT":
                data = LogOut();
                break;
            case "REQUESTGROUP":
                data = RequestGroupOperation();
                break;

            case "GETRGDETAILS":
                data = GetRGDetails();
                break;

            case "UPDATERG":
                data = UpdateRG();
                break;

            case "DELETERG":
                data = RemoveRG();
                break;

            case "SEARCHRG":
                data = SearchRG();
                break;

            case "CHANGEPWD":
                data = ChangePassword();
                break;
            case "GETPORTERLIST":
                data = GetPorterList();
                break;
            case "UPDATESCHBREAK":
                data = UpdateSchBreak();
                break;
            case "GETPORTERBREAKS":
                data = GetPorterBreaks();
                break;
            case "GETPORTERGROUPS":
                data = GetPorterGroups();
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
    public DataSet GetPorterBreaks()
    {
        string Search = (string.IsNullOrEmpty(Request.QueryString["Search"])) ? string.Empty : Request.QueryString["Search"].ToString().ToUpper(),
              PageSize = ((!string.IsNullOrEmpty(Request.QueryString["PageSize"])) ? Request.QueryString["PageSize"].ToString().ToUpper() : "15"),
              PageIndex = ((!string.IsNullOrEmpty(Request.QueryString["PageIndex"])) ? Request.QueryString["PageIndex"].ToString().ToUpper() : "1");

        DataSet dt = DataAccess.GetRecordss("SP_GETPORTERBREAKS", "@SEARCH", Search, "@PAGEINDEX", PageIndex, "@PAGESIZE", PageSize);
        return dt;

    }
    public DataSet GetPorterGroups()
    {
        DataSet ds = new DataSet();
        DataTable dt = DataAccess.GetRecords("SP_GETGROUPS").Copy();
        ds.Tables.Add(dt);
        return ds;
    }
    public DataSet GetPorterList()
    {
        DataSet ds = new DataSet();
        string search = ((!string.IsNullOrEmpty(Request.QueryString["SEARCH"])) ? Request.QueryString["SEARCH"].ToString() : "");

        //   search = AESEncrytDecry.DecryptStringAES(search);

        DataTable dt = DataAccess.GetRecords("SP_GETPORTERLIST", "@SEARCH", search).Copy();
        ds.Tables.Add(dt);
        return ds;

    }
    private DataSet UpdateSchBreak()
    {

        string porterid = ((!string.IsNullOrEmpty(Request.QueryString["PorterId"])) ? Request.QueryString["PorterId"].ToString() : ""),
            dur = ((!string.IsNullOrEmpty(Request.QueryString["Duration"])) ? Request.QueryString["Duration"].ToString() : ""),
            StartTime = ((!string.IsNullOrEmpty(Request.QueryString["StartTime"])) ? Request.QueryString["StartTime"].ToString() : ""),
            action = ((!string.IsNullOrEmpty(Request.QueryString["ACTION"])) ? Request.QueryString["ACTION"].ToString() : ""),
              updatedby = ((!string.IsNullOrEmpty(Request.QueryString["UPTBY"])) ? Request.QueryString["UPTBY"].ToString() : ""),

            Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString() : "");

        porterid = ((!string.IsNullOrEmpty(porterid)) ? AESEncrytDecry.DecryptStringAES(porterid) : string.Empty); dur = ((!string.IsNullOrEmpty(dur)) ? AESEncrytDecry.DecryptStringAES(dur) : string.Empty);
        StartTime = ((!string.IsNullOrEmpty(StartTime)) ? AESEncrytDecry.DecryptStringAES(StartTime) : string.Empty);
        action = ((!string.IsNullOrEmpty(action)) ? AESEncrytDecry.DecryptStringAES(action) : string.Empty);
        Id = ((!string.IsNullOrEmpty(Id)) ? AESEncrytDecry.DecryptStringAES(Id) : string.Empty);
        updatedby = ((!string.IsNullOrEmpty(updatedby)) ? AESEncrytDecry.DecryptStringAES(updatedby) : string.Empty);

        DataTable table = generate();
        DataRow row = table.NewRow();
        string Result = DataAccess.UpdateSchBreak(porterid, dur, StartTime, action, Id, updatedby).Rows[0]["RESULT"].ToString();
        row["RESULT"] = Result;
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }

    private DataSet ChangePassword()
    {
        string password = ((!string.IsNullOrEmpty(Request.QueryString["PWD"])) ? Request.QueryString["PWD"].ToString() : ""),
               id = (string.IsNullOrEmpty(Request.QueryString["USERID"])) ? string.Empty : Request.QueryString["USERID"].ToString().ToUpper();
        bool result = (DataLayer.ChangePwd(id, password, "CHANGE").Rows[0]["RESULT"].ToString() == "TRUE");
        DataTable table = generate();
        DataRow row = table.NewRow();
        if (result)
            row["RESULT"] = "TRUE";
        else
            row["RESULT"] = "FALSE";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }

    //public DataSet LocationGroup()
    //{
    //    string GroupId = ((!string.IsNullOrEmpty(Request.QueryString["GROUPID"])) ? Request.QueryString["GROUPID"].ToString().ToUpper() : "0"),
    //        GroupName = ((!string.IsNullOrEmpty(Request.QueryString["GROUPNAME"])) ? Request.QueryString["GROUPNAME"].ToString().ToUpper() : ""),
    //        UserIds = ((!string.IsNullOrEmpty(Request.QueryString["USERIDS"])) ? Request.QueryString["USERIDS"].ToString() : ""),
    //        LocationIds = ((!string.IsNullOrEmpty(Request.QueryString["LOCATIONIDS"])) ? Request.QueryString["LOCATIONIDS"].ToString() : ""),
    //        process = ((!string.IsNullOrEmpty(Request.QueryString["MODE"])) ? Request.QueryString["MODE"].ToString().ToUpper() : "");

    //    DataSet DS = new DataSet();
    //    DS = DataAccess.GroupDetails(GroupId, GroupName, UserIds, LocationIds, process);

    //    return DS;

    //}
    public DataSet LocationGroup()
    {
        string GroupId = ((!string.IsNullOrEmpty(Request.QueryString["GROUPID"])) ? Request.QueryString["GROUPID"].ToString().ToUpper() : "0"),
            GroupName = ((!string.IsNullOrEmpty(Request.QueryString["GROUPNAME"])) ? Request.QueryString["GROUPNAME"].ToString().ToUpper() : ""),
            UserIds = ((!string.IsNullOrEmpty(Request.QueryString["USERIDS"])) ? Request.QueryString["USERIDS"].ToString() : ""),
            LocationIds = ((!string.IsNullOrEmpty(Request.QueryString["LOCATIONIDS"])) ? Request.QueryString["LOCATIONIDS"].ToString() : ""),
            process = ((!string.IsNullOrEmpty(Request.QueryString["MODE"])) ? Request.QueryString["MODE"].ToString().ToUpper() : "");

        DataSet DS = new DataSet();
        DS = DataAccess.GroupDetails(GroupId, GroupName, UserIds, LocationIds, process);

        return DS;

    }
    public DataSet DepartmentGroup()
    {
        string DeptId = ((!string.IsNullOrEmpty(Request.QueryString["DEPARTMENTID"])) ? Request.QueryString["DEPARTMENTID"].ToString().ToUpper() : "0"),
            DeptName = ((!string.IsNullOrEmpty(Request.QueryString["DEPARTMENTNAME"])) ? Request.QueryString["DEPARTMENTNAME"].ToString().ToUpper() : ""),
            LocationIds = ((!string.IsNullOrEmpty(Request.QueryString["LOCATIONIDS"])) ? Request.QueryString["LOCATIONIDS"].ToString() : ""),
            building = ((!string.IsNullOrEmpty(Request.QueryString["BUILDINGNAME"])) ? Request.QueryString["BUILDINGNAME"].ToString() : ""),
            process = ((!string.IsNullOrEmpty(Request.QueryString["MODE"])) ? Request.QueryString["MODE"].ToString().ToUpper() : "");

        DataSet DS = new DataSet();
        DS = DataAccess.DepartmentDetails(DeptId, DeptName, LocationIds, building, process);

        return DS;

    }
    public DataSet GetCategories()
    {
        DataSet ds = new DataSet();
        string search = ((!string.IsNullOrEmpty(Request.QueryString["SEARCH"])) ? Request.QueryString["SEARCH"].ToString() : "");
        search = AESEncrytDecry.DecryptStringAES(search);
        DataTable dt = DataAccess.GetRecords("SP_CATEGORYMASTER_GET", "@SEARCH", search).Copy();
        ds.Tables.Add(dt);
        return ds;

    }
    public DataSet GetPorters()
    {
        DataSet ds = new DataSet();
        string search = ((!string.IsNullOrEmpty(Request.QueryString["SEARCH"])) ? Request.QueryString["SEARCH"].ToString() : "");
        string building = ((!string.IsNullOrEmpty(Request.QueryString["BUILDING"])) ? Request.QueryString["BUILDING"].ToString() : "");
        search = AESEncrytDecry.DecryptStringAES(search);
        building = AESEncrytDecry.DecryptStringAES(building);
        DataTable dt = DataAccess.GetRecords("SP_GETPORTER", "@SEARCH", search, "@BUILDING", building).Copy();
        ds.Tables.Add(dt);
        return ds;

    }
    public DataSet ResetPassword()
    {
        DataSet ds = new DataSet();
        string UserID = ((!string.IsNullOrEmpty(Request.QueryString["USERID"])) ? Request.QueryString["USERID"].ToString() : "");
        DataTable dt = DataAccess.GetRecords("SP_RESETPASSWORD", "@USERID", UserID).Copy();
        ds.Tables.Add(dt);
        return ds;
    }
    public DataSet GetLocations()
    {
        string Search = (string.IsNullOrEmpty(Request.QueryString["Search"])) ? string.Empty : Request.QueryString["Search"].ToString(),
              PageSize = ((!string.IsNullOrEmpty(Request.QueryString["PageSize"])) ? Request.QueryString["PageSize"].ToString() : "15"),
              PageIndex = ((!string.IsNullOrEmpty(Request.QueryString["PageIndex"])) ? Request.QueryString["PageIndex"].ToString() : "1");

        Search = AESEncrytDecry.DecryptStringAES(Search); PageIndex = AESEncrytDecry.DecryptStringAES(PageIndex); PageSize = AESEncrytDecry.DecryptStringAES(PageSize);

        DataSet dt = DataAccess.GetRecordss("SP_GETLOCATIONS", "@SEARCH", Search, "@PAGEINDEX", PageIndex, "@PAGESIZE", PageSize);
        return dt;

    }

    public DataSet GetUsers()
    {
        string Search = (string.IsNullOrEmpty(Request.QueryString["Search"])) ? string.Empty : Request.QueryString["Search"].ToString().ToUpper(),
              PageSize = ((!string.IsNullOrEmpty(Request.QueryString["PageSize"])) ? Request.QueryString["PageSize"].ToString().ToUpper() : "15"),
              PageIndex = ((!string.IsNullOrEmpty(Request.QueryString["PageIndex"])) ? Request.QueryString["PageIndex"].ToString().ToUpper() : "1");

        DataSet dt = DataAccess.GetRecordss("SP_GETUSERS", "@SEARCH", Search, "@PAGEINDEX", PageIndex, "@PAGESIZE", PageSize);
        return dt;

    }


    public DataSet GetPerformLogs()
    {
        string Search = (string.IsNullOrEmpty(Request.QueryString["SEARCH"])) ? string.Empty : Request.QueryString["SEARCH"].ToString(),
            ReqID = (string.IsNullOrEmpty(Request.QueryString["REQUESTID"])) ? string.Empty : Request.QueryString["REQUESTID"].ToString(),
            Status = (string.IsNullOrEmpty(Request.QueryString["STATUS"])) ? string.Empty : Request.QueryString["STATUS"].ToString(),
            From = (string.IsNullOrEmpty(Request.QueryString["FROM"])) ? string.Empty : Request.QueryString["FROM"].ToString(),
            To = (string.IsNullOrEmpty(Request.QueryString["TO"])) ? string.Empty : Request.QueryString["TO"].ToString(),
              PageSize = ((!string.IsNullOrEmpty(Request.QueryString["PageSize"])) ? Request.QueryString["PageSize"].ToString() : "15"),
              PageIndex = ((!string.IsNullOrEmpty(Request.QueryString["PageIndex"])) ? Request.QueryString["PageIndex"].ToString() : "1");

        Search = AESEncrytDecry.DecryptStringAES(Search); ReqID = AESEncrytDecry.DecryptStringAES(ReqID); Status = AESEncrytDecry.DecryptStringAES(Status);
        From = AESEncrytDecry.DecryptStringAES(From); To = AESEncrytDecry.DecryptStringAES(To); PageIndex = AESEncrytDecry.DecryptStringAES(PageIndex);
        PageSize = AESEncrytDecry.DecryptStringAES(PageSize);

        DataSet dt = DataAccess.PerformLogs("SP_GETPERFORMRESPONSES", Search, ReqID, Status, From, To, PageIndex, PageSize);
        return dt;

    }
    public DataSet GetPageByRole()
    {
        string ROLEID = ((!string.IsNullOrEmpty(Request.QueryString["ROLEID"])) ? Request.QueryString["ROLEID"].ToString().ToUpper() : "");

        DataTable dt = DataAccess.GetRecords("SP_GETPAGESBYROLE", "@ROLEID", ROLEID);
        DataSet DS = new DataSet(); DS.Tables.Add(dt);
        return DS;

    }

    private DataSet updatePorters()
    {
        string PorterName = ((!string.IsNullOrEmpty(Request.QueryString["PORTERNAME"])) ? Request.QueryString["PORTERNAME"].ToString() : ""),
            Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString() : ""),
            UserID = ((!string.IsNullOrEmpty(Request.QueryString["USERID"])) ? Request.QueryString["USERID"].ToString() : ""),
            Password = ((!string.IsNullOrEmpty(Request.QueryString["PASSWORD"])) ? Request.QueryString["PASSWORD"].ToString() : ""),
            Heavy = ((!string.IsNullOrEmpty(Request.QueryString["HEAVY"])) ? Request.QueryString["HEAVY"].ToString() : ""),
            IsActive = ((!string.IsNullOrEmpty(Request.QueryString["ISACTIVE"])) ? Request.QueryString["ISACTIVE"].ToString() : ""),
            IsBP = ((!string.IsNullOrEmpty(Request.QueryString["BLOODPRODUCT"])) ? Request.QueryString["BLOODPRODUCT"].ToString() : ""),
            IsHaywood = ((!string.IsNullOrEmpty(Request.QueryString["HAYWOOD"])) ? Request.QueryString["HAYWOOD"].ToString() : ""),
            IsRoyalStoke = ((!string.IsNullOrEmpty(Request.QueryString["ROYALSTOKE"])) ? Request.QueryString["ROYALSTOKE"].ToString() : ""),
            IsMGas = ((!string.IsNullOrEmpty(Request.QueryString["MEDICALGAS"])) ? Request.QueryString["MEDICALGAS"].ToString() : ""),
            IsWaste = ((!string.IsNullOrEmpty(Request.QueryString["WASTE"])) ? Request.QueryString["WASTE"].ToString() : ""),
            IsSupervisor = ((!string.IsNullOrEmpty(Request.QueryString["SUPERVISOR"])) ? Request.QueryString["SUPERVISOR"].ToString() : ""),
            IsPharmacy = ((!string.IsNullOrEmpty(Request.QueryString["PHARMACY"])) ? Request.QueryString["PHARMACY"].ToString() : ""),

            IsSPECIMEN = ((!string.IsNullOrEmpty(Request.QueryString["SPECIMEN"])) ? Request.QueryString["SPECIMEN"].ToString() : ""),
            IsLIGHTTASK = ((!string.IsNullOrEmpty(Request.QueryString["LIGHTTASK"])) ? Request.QueryString["LIGHTTASK"].ToString() : ""),
            IsDESEASEDPATIENT = ((!string.IsNullOrEmpty(Request.QueryString["DESEASEDPATIENT"])) ? Request.QueryString["DESEASEDPATIENT"].ToString() : "");


        Id = AESEncrytDecry.DecryptStringAES(Id); PorterName = AESEncrytDecry.DecryptStringAES(PorterName); UserID = AESEncrytDecry.DecryptStringAES(UserID); Password = AESEncrytDecry.DecryptStringAES(Password);
        Heavy = AESEncrytDecry.DecryptStringAES(Heavy); IsActive = AESEncrytDecry.DecryptStringAES(IsActive); IsPharmacy = AESEncrytDecry.DecryptStringAES(IsPharmacy); IsBP = AESEncrytDecry.DecryptStringAES(IsBP);
        IsMGas = AESEncrytDecry.DecryptStringAES(IsMGas); IsWaste = AESEncrytDecry.DecryptStringAES(IsWaste); IsSupervisor = AESEncrytDecry.DecryptStringAES(IsSupervisor); IsHaywood = AESEncrytDecry.DecryptStringAES(IsHaywood);
        IsRoyalStoke = AESEncrytDecry.DecryptStringAES(IsRoyalStoke);

        IsSPECIMEN = AESEncrytDecry.DecryptStringAES(IsSPECIMEN); IsLIGHTTASK = AESEncrytDecry.DecryptStringAES(IsLIGHTTASK); IsDESEASEDPATIENT = AESEncrytDecry.DecryptStringAES(IsDESEASEDPATIENT);

        DataTable table = generate(); DataRow row = table.NewRow();

        if (Id != "Invalid Input" && PorterName != "Invalid Input" && UserID != "Invalid Input" && Password != "Invalid Input" && Heavy != "Invalid Input" && IsActive != "Invalid Input" && IsPharmacy != "Invalid Input" && IsBP != "Invalid Input" && IsMGas != "Invalid Input" && IsWaste != "Invalid Input"
             && IsSupervisor != "Invalid Input" && IsHaywood != "Invalid Input" && IsRoyalStoke != "Invalid Input" && IsSPECIMEN != "Invalid Input" && IsLIGHTTASK != "Invalid Input" && IsDESEASEDPATIENT != "Invalid Input")
        {
            string Result = DataAccess.UpdatePorter(Id, PorterName, UserID, Password, Heavy, IsActive, IsPharmacy, IsBP, IsMGas, IsWaste, IsSupervisor, IsHaywood, IsRoyalStoke, IsSPECIMEN, IsLIGHTTASK, IsDESEASEDPATIENT).Rows[0]["RESULT"].ToString();
            row["RESULT"] = Result;
        }
        else
            row["RESULT"] = "FALSE";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }
    private DataSet SetCategories()
    {
        string Category = ((!string.IsNullOrEmpty(Request.QueryString["CATEGORY"])) ? Request.QueryString["CATEGORY"].ToString() : ""),
            Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString() : ""),
            TAT = ((!string.IsNullOrEmpty(Request.QueryString["TAT"])) ? Request.QueryString["TAT"].ToString() : ""),
            TStart = ((!string.IsNullOrEmpty(Request.QueryString["THSTART"])) ? Request.QueryString["THSTART"].ToString() : ""),
            TEnd = ((!string.IsNullOrEmpty(Request.QueryString["THEND"])) ? Request.QueryString["THEND"].ToString() : ""),
            Priority = ((!string.IsNullOrEmpty(Request.QueryString["PRIORITY"])) ? Request.QueryString["PRIORITY"].ToString() : ""),
            Routine = ((!string.IsNullOrEmpty(Request.QueryString["ROUTINE"])) ? Request.QueryString["ROUTINE"].ToString() : ""),
            PorterTask = ((!string.IsNullOrEmpty(Request.QueryString["PORTERTASK"])) ? Request.QueryString["PORTERTASK"].ToString() : ""),
            Heavy = ((!string.IsNullOrEmpty(Request.QueryString["HEAVY"])) ? Request.QueryString["HEAVY"].ToString() : ""),
            IsActive = ((!string.IsNullOrEmpty(Request.QueryString["ISACTIVE"])) ? Request.QueryString["ISACTIVE"].ToString() : ""),
            TwoPorter = ((!string.IsNullOrEmpty(Request.QueryString["TWOPORTER"])) ? Request.QueryString["TWOPORTER"].ToString() : ""),
            IsHaywood = ((!string.IsNullOrEmpty(Request.QueryString["HAYWOOD"])) ? Request.QueryString["HAYWOOD"].ToString() : ""),
            IsRoyalStoke = ((!string.IsNullOrEmpty(Request.QueryString["ROYALSTOKE"])) ? Request.QueryString["ROYALSTOKE"].ToString() : ""),
            IsNoPI = ((!string.IsNullOrEmpty(Request.QueryString["NOPI"])) ? Request.QueryString["NOPI"].ToString() : ""),
            IsBP = ((!string.IsNullOrEmpty(Request.QueryString["BLOODPRODUCT"])) ? Request.QueryString["BLOODPRODUCT"].ToString() : ""),
            IsMGas = ((!string.IsNullOrEmpty(Request.QueryString["MEDICALGAS"])) ? Request.QueryString["MEDICALGAS"].ToString() : ""),
            IsWaste = ((!string.IsNullOrEmpty(Request.QueryString["WASTE"])) ? Request.QueryString["WASTE"].ToString() : ""),
            IsSupervisor = ((!string.IsNullOrEmpty(Request.QueryString["SUPERVISOR"])) ? Request.QueryString["SUPERVISOR"].ToString() : ""),
            IsPharmacy = ((!string.IsNullOrEmpty(Request.QueryString["PHARMACY"])) ? Request.QueryString["PHARMACY"].ToString() : ""),

            IsSPECIMEN = ((!string.IsNullOrEmpty(Request.QueryString["SPECIMEN"])) ? Request.QueryString["SPECIMEN"].ToString() : ""),
            IsLIGHTTASK = ((!string.IsNullOrEmpty(Request.QueryString["LIGHTTASK"])) ? Request.QueryString["LIGHTTASK"].ToString() : ""),
            IsDESEASEDPATIENT = ((!string.IsNullOrEmpty(Request.QueryString["DESEASEDPATIENT"])) ? Request.QueryString["DESEASEDPATIENT"].ToString() : "");



        Id = AESEncrytDecry.DecryptStringAES(Id); Category = AESEncrytDecry.DecryptStringAES(Category); TAT = AESEncrytDecry.DecryptStringAES(TAT); TStart = AESEncrytDecry.DecryptStringAES(TStart); TEnd = AESEncrytDecry.DecryptStringAES(TEnd); Priority = AESEncrytDecry.DecryptStringAES(Priority);
        Routine = AESEncrytDecry.DecryptStringAES(Routine); PorterTask = AESEncrytDecry.DecryptStringAES(PorterTask); Heavy = AESEncrytDecry.DecryptStringAES(Heavy); IsActive = AESEncrytDecry.DecryptStringAES(IsActive); TwoPorter = AESEncrytDecry.DecryptStringAES(TwoPorter);
        IsHaywood = AESEncrytDecry.DecryptStringAES(IsHaywood); IsRoyalStoke = AESEncrytDecry.DecryptStringAES(IsRoyalStoke); IsNoPI = AESEncrytDecry.DecryptStringAES(IsNoPI); IsPharmacy = AESEncrytDecry.DecryptStringAES(IsPharmacy); IsBP = AESEncrytDecry.DecryptStringAES(IsBP);
        IsMGas = AESEncrytDecry.DecryptStringAES(IsMGas); IsWaste = AESEncrytDecry.DecryptStringAES(IsWaste); IsSupervisor = AESEncrytDecry.DecryptStringAES(IsSupervisor);

        IsSPECIMEN = AESEncrytDecry.DecryptStringAES(IsSPECIMEN); IsLIGHTTASK = AESEncrytDecry.DecryptStringAES(IsLIGHTTASK); IsDESEASEDPATIENT = AESEncrytDecry.DecryptStringAES(IsDESEASEDPATIENT);

        DataTable table = generate();
        DataRow row = table.NewRow();

        if (Id != "Invalid Input" && Category != "Invalid Input" && TAT != "Invalid Input" && TStart != "Invalid Input" && TEnd != "Invalid Input" && Priority != "Invalid Input" && Routine != "Invalid Input" && PorterTask != "Invalid Input" && Heavy != "Invalid Input" && IsActive != "Invalid Input" && TwoPorter != "Invalid Input" && IsHaywood != "Invalid Input" && IsRoyalStoke != "Invalid Input"
            && IsNoPI != "Invalid Input" && IsPharmacy != "Invalid Input" && IsBP != "Invalid Input" && IsMGas != "Invalid Input" && IsWaste != "Invalid Input" && IsSupervisor != "Invalid Input" && IsSPECIMEN != "Invalid Input" && IsLIGHTTASK != "Invalid Input" && IsDESEASEDPATIENT != "Invalid Input")
        {
            string Result = DataAccess.UpdateCategory(Id, Category, TAT, TStart, TEnd, Priority, Routine, PorterTask, Heavy, IsActive, TwoPorter, IsHaywood, IsRoyalStoke, IsNoPI, IsPharmacy, IsBP, IsMGas, IsWaste, IsSupervisor, IsSPECIMEN, IsLIGHTTASK, IsDESEASEDPATIENT).Rows[0]["RESULT"].ToString();
            row["RESULT"] = Result;
        }
        else
            row["RESULT"] = "FALSE";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet UpdateLocations()
    {

        string zonename = ((!string.IsNullOrEmpty(Request.QueryString["ZONENAME"])) ? Request.QueryString["ZONENAME"].ToString() : ""),
            macid = ((!string.IsNullOrEmpty(Request.QueryString["MACID"])) ? Request.QueryString["MACID"].ToString() : ""),
            apname = ((!string.IsNullOrEmpty(Request.QueryString["APNAME"])) ? Request.QueryString["APNAME"].ToString() : ""),
            floorid = ((!string.IsNullOrEmpty(Request.QueryString["FLOORID"])) ? Request.QueryString["FLOORID"].ToString() : ""),
            isactive = ((!string.IsNullOrEmpty(Request.QueryString["ISACTIVE"])) ? Request.QueryString["ISACTIVE"].ToString() : ""),
            ismultiporter = ((!string.IsNullOrEmpty(Request.QueryString["ISMULTIPORTER"])) ? Request.QueryString["ISMULTIPORTER"].ToString() : ""),
            action = ((!string.IsNullOrEmpty(Request.QueryString["ACTION"])) ? Request.QueryString["ACTION"].ToString() : ""),
            nearby = ((!string.IsNullOrEmpty(Request.QueryString["NEARBY"])) ? Request.QueryString["NEARBY"].ToString() : ""),
            Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString() : ""),
            Tag = ((!string.IsNullOrEmpty(Request.QueryString["TAG"])) ? Request.QueryString["TAG"].ToString() : "");

        zonename = AESEncrytDecry.DecryptStringAES(zonename); macid = AESEncrytDecry.DecryptStringAES(macid); apname = AESEncrytDecry.DecryptStringAES(apname); floorid = AESEncrytDecry.DecryptStringAES(floorid);
        isactive = AESEncrytDecry.DecryptStringAES(isactive); ismultiporter = AESEncrytDecry.DecryptStringAES(ismultiporter); action = AESEncrytDecry.DecryptStringAES(action); nearby = AESEncrytDecry.DecryptStringAES(nearby);
        Id = AESEncrytDecry.DecryptStringAES(Id); Tag = AESEncrytDecry.DecryptStringAES(Tag);


        DataTable table = generate();
        DataRow row = table.NewRow();
        string Result = DataAccess.UpdateLocations(zonename, macid, apname, floorid, isactive, ismultiporter, action, nearby, Id, Tag).Rows[0]["RESULT"].ToString();
        row["RESULT"] = Result;
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet UpdateUser()
    {

        string username = ((!string.IsNullOrEmpty(Request.QueryString["USERNAME"])) ? Request.QueryString["USERNAME"].ToString() : ""),
            mid = ((!string.IsNullOrEmpty(Request.QueryString["MID"])) ? Request.QueryString["MID"].ToString() : ""),
            RoleID = ((!string.IsNullOrEmpty(Request.QueryString["ROLENAME"])) ? Request.QueryString["ROLENAME"].ToString() : ""),
            isactive = ((!string.IsNullOrEmpty(Request.QueryString["ISACTIVE"])) ? Request.QueryString["ISACTIVE"].ToString() : ""),
            action = ((!string.IsNullOrEmpty(Request.QueryString["ACTION"])) ? Request.QueryString["ACTION"].ToString() : ""),
            nearby = ((!string.IsNullOrEmpty(Request.QueryString["NEARBY"])) ? Request.QueryString["NEARBY"].ToString() : ""),
            Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString() : "");

        username = ((!string.IsNullOrEmpty(username)) ? AESEncrytDecry.DecryptStringAES(username) : string.Empty); mid = ((!string.IsNullOrEmpty(mid)) ? AESEncrytDecry.DecryptStringAES(mid) : string.Empty); RoleID = ((!string.IsNullOrEmpty(RoleID)) ? AESEncrytDecry.DecryptStringAES(RoleID) : string.Empty);
        isactive = ((!string.IsNullOrEmpty(isactive)) ? AESEncrytDecry.DecryptStringAES(isactive) : string.Empty); action = ((!string.IsNullOrEmpty(action)) ? AESEncrytDecry.DecryptStringAES(action) : string.Empty); nearby = ((!string.IsNullOrEmpty(nearby)) ? AESEncrytDecry.DecryptStringAES(nearby) : string.Empty);
        Id = ((!string.IsNullOrEmpty(Id)) ? AESEncrytDecry.DecryptStringAES(Id) : string.Empty);

        DataTable table = generate();
        DataRow row = table.NewRow();
        string Result = DataAccess.UpdateUsers(username, mid, RoleID, isactive, action, nearby, Id).Rows[0]["RESULT"].ToString();
        row["RESULT"] = Result;
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet setRoleValus()
    {

        string ROLEID = ((!string.IsNullOrEmpty(Request.QueryString["ROLEID"])) ? Request.QueryString["ROLEID"].ToString() : ""),
            TREEID = ((!string.IsNullOrEmpty(Request.QueryString["TREEID"])) ? Request.QueryString["TREEID"].ToString() : ""),
            Value = ((!string.IsNullOrEmpty(Request.QueryString["VALUE"])) ? Request.QueryString["VALUE"].ToString() : ""),
            isactive = ((!string.IsNullOrEmpty(Request.QueryString["ISACTIVE"])) ? Request.QueryString["ISACTIVE"].ToString() : "");

        DataTable table = generate();
        DataRow row = table.NewRow();
        string Result = DataAccess.setRoleValues(ROLEID, TREEID, Value, isactive).Rows[0]["RESULT"].ToString();
        row["RESULT"] = Result;
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet UpdateRoleValus()
    {
        //UPDATEROLE & ROLENAME = " + RoleName + " & ISACTIVE = " + Isactive + " & ACTION = " + Action + " & TREEID = " + ETreeID + " & ID = " + ERoleID,
        string ROLENAME = ((!string.IsNullOrEmpty(Request.QueryString["ROLENAME"])) ? Request.QueryString["ROLENAME"].ToString() : ""),
            TREEID = ((!string.IsNullOrEmpty(Request.QueryString["TREEID"])) ? Request.QueryString["TREEID"].ToString() : ""),
            ACTION = ((!string.IsNullOrEmpty(Request.QueryString["ACTION"])) ? Request.QueryString["ACTION"].ToString() : ""),
            ISACTIVE = ((!string.IsNullOrEmpty(Request.QueryString["ISACTIVE"])) ? Request.QueryString["ISACTIVE"].ToString() : ""),
            ID = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString() : "");

        ROLENAME = ((!string.IsNullOrEmpty(ROLENAME)) ? AESEncrytDecry.DecryptStringAES(ROLENAME) : string.Empty); ACTION = ((!string.IsNullOrEmpty(ACTION)) ? AESEncrytDecry.DecryptStringAES(ACTION) : string.Empty);
        TREEID = ((!string.IsNullOrEmpty(TREEID)) ? AESEncrytDecry.DecryptStringAES(TREEID) : string.Empty); ID = ((!string.IsNullOrEmpty(ID)) ? AESEncrytDecry.DecryptStringAES(ID) : string.Empty);
        ISACTIVE = ((!string.IsNullOrEmpty(ISACTIVE)) ? AESEncrytDecry.DecryptStringAES(ISACTIVE) : string.Empty);

        DataTable table = generate();
        DataRow row = table.NewRow();
        string Result = DataAccess.UpdateRoleValues(ROLENAME, TREEID, ACTION, ISACTIVE, ID).Rows[0]["RESULT"].ToString();
        row["RESULT"] = Result;
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }



    private DataSet GetSearchedLocationGM()
    {
        var sb = new StringBuilder();
        string Location = ((!string.IsNullOrEmpty(Request.QueryString["LOCATION"])) ? Request.QueryString["LOCATION"].ToString().ToUpper() : ""),
             Gpid = ((!string.IsNullOrEmpty(Request.QueryString["GROUPID"])) ? Request.QueryString["GROUPID"].ToString().ToUpper() : ""),
        sType = ((!string.IsNullOrEmpty(Request.QueryString["STYPE"])) ? Request.QueryString["STYPE"].ToString().ToUpper() : ""); ;
        HtmlTable Tmptable = new HtmlTable() { Width = "90%" }; Tmptable.Attributes.Add("style", "margin-left:10%;"); Tmptable.Attributes.Add("class", "ZoneLocation");


        HtmlGenericControl ul = new HtmlGenericControl("ul"); ul.Attributes.Add("class", "LocationList");


        if (!string.IsNullOrEmpty(Location))
        {
            DataTable DtSearchedLocations = DataLayer.GetGroupLocation(Location, Gpid, sType);
            foreach (DataRow dr in DtSearchedLocations.Rows)
            {
                HtmlGenericControl li = new HtmlGenericControl("li") { ID = sType + "Loc-" + dr["Id"].ToString(), ClientIDMode = ClientIDMode.Static };
                // HtmlImage img = new HtmlImage() { Src = "../images/location.png", Width = 30 }; img.Attributes.Add("style", "padding-right:15px;");
                HtmlGenericControl span = new HtmlGenericControl("span") { InnerHtml = dr["ZONENAME"].ToString().Trim().ToUpper() };
                HtmlImage Addimg = new HtmlImage() { Src = (dr["PROCESS"].ToString().Trim().ToUpper() == "1") ? "../images/add1.png" : "../images/adddis.png", Width = 35 }; Addimg.Attributes.Add("style", "padding-right:15px;");
                //  li.Controls.Add(img);
                if (dr["PROCESS"].ToString().Trim().ToUpper() == "1")
                    Addimg.Attributes.Add("onclick", "AddLocation('" + dr["Id"] + "','" + dr["ZONENAME"].ToString().Trim().ToUpper() + "','" + sType + "')");
                li.Controls.Add(Addimg); li.Controls.Add(span);

                ul.Controls.Add(li);
            }

        }
        ul.RenderControl(new HtmlTextWriter(new StringWriter(sb)));
        DataTable table = generate();
        DataRow row = table.NewRow();
        row["RESULT"] = sb.ToString();
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }





    private DataSet GetSearchedLocation()
    {
        var sb = new StringBuilder();
        string Location = ((!string.IsNullOrEmpty(Request.QueryString["LOCATION"])) ? Request.QueryString["LOCATION"].ToString().ToUpper() : ""),
            CurIds = ((!string.IsNullOrEmpty(Request.QueryString["CURIDS"])) ? Request.QueryString["CURIDS"].ToString().ToUpper() : "");
        HtmlTable Tmptable = new HtmlTable() { Width = "90%" }; Tmptable.Attributes.Add("style", "margin-left:10%;"); Tmptable.Attributes.Add("class", "ZoneLocation");


        HtmlGenericControl ul = new HtmlGenericControl("ul"); ul.Attributes.Add("class", "LocationList");


        if (!string.IsNullOrEmpty(Location))
        {
            DataTable DtSearchedLocations = DataAccess.GetRecords("SP_SEARCHLOCATION", "@LOCATION", Location, "@CURIDS", CurIds);
            foreach (DataRow dr in DtSearchedLocations.Rows)
            {
                HtmlGenericControl li = new HtmlGenericControl("li") { ID = "LMLoc-" + dr["Id"].ToString(), ClientIDMode = ClientIDMode.Static };
                HtmlImage img = new HtmlImage() { Src = "../images/location.png", Width = 30 }; img.Attributes.Add("style", "padding-right:15px;");
                HtmlGenericControl span = new HtmlGenericControl("span") { InnerHtml = dr["ZONENAME"].ToString().Trim().ToUpper() };
                li.Controls.Add(img); li.Controls.Add(span);
                li.Attributes.Add("onclick", "BindLocation('" + dr["Id"] + "','" + dr["ZONENAME"].ToString().Trim().ToUpper() + "','" + dr["HAYWOOD"].ToString().Trim().ToUpper() + "')");
                ul.Controls.Add(li);
            }

        }
        ul.RenderControl(new HtmlTextWriter(new StringWriter(sb)));
        DataTable table = generate();
        DataRow row = table.NewRow();
        row["RESULT"] = sb.ToString();
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }
    private DataSet SaveRole()
    {
        string ROLENAME = ((!string.IsNullOrEmpty(Request.QueryString["ROLENAME"])) ? Request.QueryString["ROLENAME"].ToString().ToUpper() : ""),
            ROLEID = ((!string.IsNullOrEmpty(Request.QueryString["ROLEID"])) ? Request.QueryString["ROLEID"].ToString().ToUpper() : ""),
            TREEID = ((!string.IsNullOrEmpty(Request.QueryString["TREEID"])) ? Request.QueryString["TREEID"].ToString().ToUpper() : "");
        DataTable table = generate();
        DataRow row = table.NewRow();

        if (ROLEID.Length == 0)
        {
            string Result = DataAccess.RoleMaster(string.Empty, ROLENAME, true, "INSERTANDGET", string.Empty).Rows[0]["RESULT"].ToString();
            ROLEID = (Result == "FALSE") ? string.Empty : Result;
        }
        if (!string.IsNullOrEmpty(ROLEID))
        {
            string Result = DataAccess.RoleMaster(ROLEID, ROLENAME, true, "UPDATEROLENAME", string.Empty).Rows[0]["RESULT"].ToString();
            if (Result == "TRUE")
            {
                RemoveRole(ROLEID);
                foreach (string TID in TREEID.Split('_'))
                    BindPagewithRole(TID, ROLEID);
            }
            row["RESULT"] = Result;
        }
        else
        {
            row["RESULT"] = "FALSE";
        }
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }
    private DataSet DeleteRole()
    {
        string ROLEID = ((!string.IsNullOrEmpty(Request.QueryString["ROLEID"])) ? Request.QueryString["ROLEID"].ToString().ToUpper() : "");
        DataTable table = generate();
        DataRow row = table.NewRow();
        if (!string.IsNullOrEmpty(ROLEID))
        {
            string Result = DataAccess.RoleMaster(ROLEID, string.Empty, true, "DELETE", string.Empty).Rows[0]["RESULT"].ToString();
            row["RESULT"] = Result;
            if (Result == "TRUE")
                RemoveRole(ROLEID);
        }
        else
        {
            row["RESULT"] = "FALSE";
        }
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }
    private void BindPagewithRole(string TID, string ROLEID)
    {
        DataAccess.RoleMaster(ROLEID, string.Empty, true, "BINDPAGE", TID);
    }

    private void RemoveRole(string RoleID)
    {
        DataAccess.RoleMaster(RoleID, string.Empty, true, "REMOVEROLERELATION", string.Empty);
    }

    private DataSet Mapping()
    {
        string PorterId = ((!string.IsNullOrEmpty(Request.QueryString["PORTERID"])) ? Request.QueryString["PORTERID"].ToString().ToUpper() : ""),
            TagId = ((!string.IsNullOrEmpty(Request.QueryString["TAGID"])) ? Request.QueryString["TAGID"].ToString().ToUpper() : "");
        bool res = (DataAccess.TagMaster("MAPPING", PorterId, TagId, false).Rows[0]["RESULT"].ToString() == "TRUE");
        DataTable table = generate();
        DataRow row = table.NewRow();
        if (res)
            row["RESULT"] = "TRUE";
        else
            row["RESULT"] = "FALSE";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }

    private DataSet GetMappingRecords()
    {
        int status = Convert.ToInt32(((!string.IsNullOrEmpty(Request.QueryString["STATUS"])) ? Request.QueryString["STATUS"].ToString().ToUpper() : "0"));
        DataTable table = new DataTable();
        table = DataAccess.getRecords("SP_GETMAPPINGRECORDS").Tables[status].Copy();
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet GetFloorsLocations()
    {
        DataTable table = new DataTable();
        table = DataAccess.getRecords("SP_GETFLOORS_LOCATIONS").Tables[0].Copy();
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet GetRoles()
    {
        DataTable table = new DataTable();
        table = DataAccess.getRecords("SP_GETROLES_USERS").Tables[0].Copy();
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet GetRolesWebUser()
    {
        DataTable table = new DataTable();
        string search = ((!string.IsNullOrEmpty(Request.QueryString["SEARCH"])) ? Request.QueryString["SEARCH"].ToString().ToUpper() : "");
        table = DataAccess.GetRecord("SP_GETROLES_WEBUSERS", "@SEARCH", search).Tables[0].Copy();
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }

    private DataSet LogOut()
    {
        ClearSession();
        DataTable table = generate();
        DataRow row = table.NewRow();
        row["RESULT"] = "../Login.aspx";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }

    private void ClearSession()
    {
        Session["ID"] = null;
        Session["NAME"] = null;
        Session["PASSWORD"] = null;
        Session["ROLE"] = null;
    }

    private DataSet ModifyIsEmpty(DataSet ds)
    {
        DataTable table, table2 = ds.Tables[1].Copy(); ; DataRow row;
        table = GenerateDynamic(ds.Tables[0]); row = table.NewRow();
        foreach (DataColumn col in table.Columns)
            row[col.ColumnName] = "0";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table); DS.Tables.Add(table2);
        return DS;
    }

    private DataTable GenerateDynamic(DataTable dt)
    {
        DataColumn column;
        var table = new DataTable() { TableName = "TBDYN" };
        foreach (DataColumn col in dt.Columns)
        {
            column = new DataColumn();
            column.DataType = System.Type.GetType("System.String");
            column.ColumnName = col.ColumnName;
            table.Columns.Add(column);
        }
        return table;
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

    private void setSession(string Role)
    {
        Session["ID"] = Role.Split('_')[0].ToString();
        Session["NAME"] = Role.Split('_')[1].ToString();
        Session["PASSWORD"] = Role.Split('_')[2].ToString();
        Session["ROLE"] = Role.Split('_')[3].ToString();
    }
    private DataSet UpdatePassword()
    {
        string password = ((!string.IsNullOrEmpty(Request.QueryString["PWD"])) ? Request.QueryString["PWD"].ToString() : ""),
               id = (string.IsNullOrEmpty(Request.QueryString["USERID"])) ? string.Empty : Request.QueryString["USERID"].ToString().ToUpper();
        bool result = (DataAccess.UserMaster(id, string.Empty, string.Empty, password, string.Empty, true, "UPDATE").Rows[0]["RESULT"].ToString() == "TRUE");
        DataTable table = generate();
        DataRow row = table.NewRow();
        if (result)
            row["RESULT"] = "TRUE";
        else
            row["RESULT"] = "FALSE";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }
    private DataSet MailSettings()
    {
        string fromMail = ((!string.IsNullOrEmpty(Request.QueryString["FROM"])) ? Request.QueryString["FROM"].ToString() : ""),
               To = ((!string.IsNullOrEmpty(Request.QueryString["TO"])) ? Request.QueryString["TO"].ToString() : ""),
               cc = ((!string.IsNullOrEmpty(Request.QueryString["CC"])) ? Request.QueryString["CC"].ToString() : ""),
               TATTo = ((!string.IsNullOrEmpty(Request.QueryString["TATTO"])) ? Request.QueryString["TATTO"].ToString() : ""),
               TATcc = ((!string.IsNullOrEmpty(Request.QueryString["TATCC"])) ? Request.QueryString["TATCC"].ToString() : ""),
               DailyTo = ((!string.IsNullOrEmpty(Request.QueryString["DAILYTO"])) ? Request.QueryString["DAILYTO"].ToString() : ""),
               Dailycc = ((!string.IsNullOrEmpty(Request.QueryString["DAILYCC"])) ? Request.QueryString["DAILYCC"].ToString() : ""),
               server = ((!string.IsNullOrEmpty(Request.QueryString["SERVER"])) ? Request.QueryString["SERVER"].ToString() : ""),
               Port = ((!string.IsNullOrEmpty(Request.QueryString["PORT"])) ? Request.QueryString["PORT"].ToString() : "");

        bool result = (DataAccess.MailMaster(fromMail, To, cc, TATTo, TATcc, DailyTo, Dailycc, server, Port, "UPDATE").Rows[0]["RESULT"].ToString() == "TRUE");
        DataTable table = generate();
        DataRow row = table.NewRow();
        if (result)
            row["RESULT"] = "TRUE";
        else
            row["RESULT"] = "FALSE";
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    public DataSet PresetOperations()
    {
        string Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString() : ""),
             Process = ((!string.IsNullOrEmpty(Request.QueryString["ACTION"])) ? Request.QueryString["ACTION"].ToString() : ""),
             Msg = ((!string.IsNullOrEmpty(Request.QueryString["MSG"])) ? Request.QueryString["MSG"].ToString() : ""),
             GroupName = ((!string.IsNullOrEmpty(Request.QueryString["GROUP"])) ? Request.QueryString["GROUP"].ToString() : "");

        Msg = AESEncrytDecry.DecryptStringAES(Msg); GroupName = AESEncrytDecry.DecryptStringAES(GroupName); Id = AESEncrytDecry.DecryptStringAES(Id); Process = AESEncrytDecry.DecryptStringAES(Process);


        DataTable dt = DataAccess.PersetMaster("SP_PRESETMASTER", Msg, GroupName, Id, Process).Tables[0];

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }


    public DataSet RequestGroupOperation()
    {
        string Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString().ToUpper() : ""),
             Process = ((!string.IsNullOrEmpty(Request.QueryString["ACTION"])) ? Request.QueryString["ACTION"].ToString().ToUpper() : ""),
             GroupName = ((!string.IsNullOrEmpty(Request.QueryString["GROUP"])) ? Request.QueryString["GROUP"].ToString().ToUpper() : ""),
             Isactive = ((!string.IsNullOrEmpty(Request.QueryString["ISACTIVE"])) ? Request.QueryString["ISACTIVE"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.RequestGroup(GroupName, Isactive, Id, Process).Tables[0];

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }
    public DataSet departmentOperation()
    {
        string Id = ((!string.IsNullOrEmpty(Request.QueryString["ID"])) ? Request.QueryString["ID"].ToString().ToUpper() : ""),
             Process = ((!string.IsNullOrEmpty(Request.QueryString["ACTION"])) ? Request.QueryString["ACTION"].ToString().ToUpper() : ""),
             Dept = ((!string.IsNullOrEmpty(Request.QueryString["DEPT"])) ? Request.QueryString["DEPT"].ToString().ToUpper() : ""),
             Is24Hrs = ((!string.IsNullOrEmpty(Request.QueryString["IS24HRS"])) ? Request.QueryString["IS24HRS"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.Departmentmaster("SP_DEPARTMENTMASTER", Dept, Is24Hrs, Id, Process).Tables[0];

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }
    private DataSet GetDeptLocation()
    {
        var sb = new StringBuilder();
        string Location = ((!string.IsNullOrEmpty(Request.QueryString["LOCATION"])) ? Request.QueryString["LOCATION"].ToString().ToUpper() : ""),
               DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        HtmlTable Tmptable = new HtmlTable() { Width = "90%" }; Tmptable.Attributes.Add("style", "margin-left:10%;"); Tmptable.Attributes.Add("class", "ZoneLocation");
        DataTable DtSearchedLocations = new DataTable();
        if (!string.IsNullOrEmpty(Location))
        {
            DtSearchedLocations = DataAccess.GetRecords("SP_SEARCHLOCATION_DEPT", "@LOCATION", Location, "@DEPTID", DeptID);
            foreach (DataRow dr in DtSearchedLocations.Rows)
            {
                HtmlTableRow tr = new HtmlTableRow(); HtmlTableCell tc = new HtmlTableCell() { Align = "left" }; RadioButton RBtn = new RadioButton() { ID = "Loc-" + dr["Id"].ToString(), Text = dr["Location"].ToString().Trim().ToUpper(), ClientIDMode = ClientIDMode.Static, GroupName = dr["Location"].ToString() };
                RBtn.Attributes.Add("onclick", "BindDeptLocation('" + dr["Id"] + "','" + dr["Location"].ToString().Trim().ToUpper() + "','" + dr["BEDID"].ToString().Trim().ToUpper() + "')");
                RBtn.Attributes.Add("style", "font-family: monospace;font-weight: bold;color: rgb(30, 70, 129);padding:8px;font-size: 14px;");
                tr.Controls.Add(tc); tc.Controls.Add(RBtn); Tmptable.Controls.Add(tr);
            }
        }
        Tmptable.RenderControl(new HtmlTextWriter(new StringWriter(sb)));
        DataTable table = generate();
        DataRow row = table.NewRow();
        row["RESULT"] = sb.ToString();
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }
    private DataSet GetDeptUser()
    {
        var sb = new StringBuilder();
        string User = ((!string.IsNullOrEmpty(Request.QueryString["USER"])) ? Request.QueryString["USER"].ToString().ToUpper() : ""),
        DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        HtmlTable Tmptable = new HtmlTable() { Width = "90%" }; Tmptable.Attributes.Add("style", "margin-left:10%;"); Tmptable.Attributes.Add("class", "ZoneLocation");
        DataTable DtSearchedLocations = new DataTable();
        if (!string.IsNullOrEmpty(User))
        {
            DtSearchedLocations = DataAccess.GetRecords("SP_SEARCHUSER_DEPT", "@USERNAME", User, "@DEPTID", DeptID);
            foreach (DataRow dr in DtSearchedLocations.Rows)
            {
                HtmlTableRow tr = new HtmlTableRow(); HtmlTableCell tc = new HtmlTableCell() { Align = "left" }; RadioButton RBtn = new RadioButton() { ID = "Loc-" + dr["Id"].ToString(), Text = dr["USERNAME"].ToString().Trim().ToUpper(), ClientIDMode = ClientIDMode.Static, GroupName = dr["USERNAME"].ToString() };
                RBtn.Attributes.Add("onclick", "BindUserLocation('" + dr["Id"] + "','" + dr["USERNAME"].ToString().Trim().ToUpper() + "')");
                RBtn.Attributes.Add("style", "font-family: monospace;font-weight: bold;color: rgb(30, 70, 129);padding:8px;font-size: 14px;");
                tr.Controls.Add(tc); tc.Controls.Add(RBtn); Tmptable.Controls.Add(tr);
            }
        }
        Tmptable.RenderControl(new HtmlTextWriter(new StringWriter(sb)));
        DataTable table = generate();
        DataRow row = table.NewRow();
        row["RESULT"] = sb.ToString();
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }


    private DataSet GetDeptPorters()
    {
        var sb = new StringBuilder();
        string Porter = ((!string.IsNullOrEmpty(Request.QueryString["PORTER"])) ? Request.QueryString["PORTER"].ToString().ToUpper() : ""),
        DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        HtmlTable Tmptable = new HtmlTable() { Width = "90%" }; Tmptable.Attributes.Add("style", "margin-left:10%;"); Tmptable.Attributes.Add("class", "ZoneLocation");
        DataTable DtSearchedLocations = new DataTable();
        if (!string.IsNullOrEmpty(Porter))
        {
            DtSearchedLocations = DataAccess.GetRecords("SP_SEARCHPORTER_DEPT", "@PORTERNAME", Porter, "@DEPTID", DeptID);
            foreach (DataRow dr in DtSearchedLocations.Rows)
            {
                HtmlTableRow tr = new HtmlTableRow(); HtmlTableCell tc = new HtmlTableCell() { Align = "left" }; RadioButton RBtn = new RadioButton() { ID = "Loc-" + dr["Id"].ToString(), Text = dr["PORTERNAME"].ToString().Trim().ToUpper(), ClientIDMode = ClientIDMode.Static, GroupName = dr["PORTERNAME"].ToString() };
                RBtn.Attributes.Add("onclick", "BindPorterLocation('" + dr["Id"] + "','" + dr["PORTERNAME"].ToString().Trim().ToUpper() + "')");
                RBtn.Attributes.Add("style", "font-family: monospace;font-weight: bold;color: rgb(30, 70, 129);padding:8px;font-size: 14px;");
                tr.Controls.Add(tc); tc.Controls.Add(RBtn); Tmptable.Controls.Add(tr);
            }
        }
        Tmptable.RenderControl(new HtmlTextWriter(new StringWriter(sb)));
        DataTable table = generate();
        DataRow row = table.NewRow();
        row["RESULT"] = sb.ToString();
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }

    public DataSet UpdateDept()
    {
        string LOCID = ((!string.IsNullOrEmpty(Request.QueryString["LOCID"])) ? Request.QueryString["LOCID"].ToString().ToUpper() : ""),
             TABLE = ((!string.IsNullOrEmpty(Request.QueryString["TABLE"])) ? Request.QueryString["TABLE"].ToString().ToUpper() : ""),
               DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.GetRecords("SP_UPDATEDEPT", "@TABLE", TABLE, "@ID", LOCID, "@DEPTID", DeptID);

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }
    public DataSet RemoveDept()
    {
        string LOCID = ((!string.IsNullOrEmpty(Request.QueryString["LOCID"])) ? Request.QueryString["LOCID"].ToString().ToUpper() : ""),
             TABLE = ((!string.IsNullOrEmpty(Request.QueryString["TABLE"])) ? Request.QueryString["TABLE"].ToString().ToUpper() : ""),
               DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.GetRecords("SP_REMOVEDEPTLOCATION", "@TABLE", TABLE, "@ID", LOCID, "@DEPTID", DeptID);

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }

    public DataSet GetDeptDetails()
    {
        string TABLE = ((!string.IsNullOrEmpty(Request.QueryString["TABLE"])) ? Request.QueryString["TABLE"].ToString().ToUpper() : ""),
               DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.GetRecords("SP_GETDEPTDETAILS", "@TABLE", TABLE, "@DEPTID", DeptID);

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }

    public DataSet GetRGDetails()
    {
        string TABLE = ((!string.IsNullOrEmpty(Request.QueryString["TABLE"])) ? Request.QueryString["TABLE"].ToString().ToUpper() : ""),
               DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.GetRecords("SP_GETRGDETAILS", "@TABLE", TABLE, "@RGID", DeptID);

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }


    public DataSet UpdateRG()
    {
        string LOCID = ((!string.IsNullOrEmpty(Request.QueryString["LOCID"])) ? Request.QueryString["LOCID"].ToString().ToUpper() : ""),
             TABLE = ((!string.IsNullOrEmpty(Request.QueryString["TABLE"])) ? Request.QueryString["TABLE"].ToString().ToUpper() : ""),
               DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.GetRecords("SP_UPDATEREQUESTGROUP", "@TABLE", TABLE, "@ID", LOCID, "@RGID", DeptID);

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }


    public DataSet RemoveRG()
    {
        string LOCID = ((!string.IsNullOrEmpty(Request.QueryString["LOCID"])) ? Request.QueryString["LOCID"].ToString().ToUpper() : ""),
             TABLE = ((!string.IsNullOrEmpty(Request.QueryString["TABLE"])) ? Request.QueryString["TABLE"].ToString().ToUpper() : ""),
               DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        DataTable dt = DataAccess.GetRecords("SP_REMOVERGDETAILS", "@TABLE", TABLE, "@ID", LOCID, "@DEPTID", DeptID);

        DataSet DS = new DataSet(); DS.Tables.Add(dt.Copy());
        return DS;
    }


    private DataSet SearchRG()
    {
        var sb = new StringBuilder();
        //string User = ((!string.IsNullOrEmpty(Request.QueryString["USER"])) ? Request.QueryString["USER"].ToString().ToUpper() : ""),
        //DeptID = ((!string.IsNullOrEmpty(Request.QueryString["DEPTID"])) ? Request.QueryString["DEPTID"].ToString().ToUpper() : "");
        string Value = ((!string.IsNullOrEmpty(Request.QueryString["VALUE"])) ? Request.QueryString["VALUE"].ToString().ToUpper() : ""),
             TABLE = ((!string.IsNullOrEmpty(Request.QueryString["TABLE"])) ? Request.QueryString["TABLE"].ToString().ToUpper() : ""),
               RGId = ((!string.IsNullOrEmpty(Request.QueryString["RGID"])) ? Request.QueryString["RGID"].ToString().ToUpper() : "");


        HtmlTable Tmptable = new HtmlTable() { Width = "90%" }; Tmptable.Attributes.Add("style", "margin-left:10%;"); Tmptable.Attributes.Add("class", "ZoneLocation");
        DataTable DtSearchedLocations = new DataTable();
        if (!string.IsNullOrEmpty(Value))
        {
            DtSearchedLocations = DataAccess.GetRecords("SP_SEARCH_REQUESTGROUP", "@VALUE", Value, "@TABLE", TABLE, "@RGID", RGId); //DataAccess.GetRecords("SP_SEARCHUSER_DEPT", "@USERNAME", User, "@DEPTID", DeptID);
            foreach (DataRow dr in DtSearchedLocations.Rows)
            {
                string ColumnName = (TABLE == "LOCATION") ? "LOCATION" : ((TABLE == "USER") ? "USERNAME" : "CATEGORYNAME");
                string BindFunction = ((TABLE == "LOCATION") ? "BindRGLocation" : ((TABLE == "USER") ? "BindRGUser" : "BindRGPorter")) + "('" + dr["Id"] + "','" + dr[ColumnName].ToString().Trim().ToUpper() + "')";
                HtmlTableRow tr = new HtmlTableRow(); HtmlTableCell tc = new HtmlTableCell() { Align = "left" }; RadioButton RBtn = new RadioButton() { ID = "Loc_" + dr["Id"].ToString(), Text = dr[ColumnName].ToString().Trim().ToUpper(), ClientIDMode = ClientIDMode.Static, GroupName = dr[ColumnName].ToString() };
                RBtn.Attributes.Add("onclick", BindFunction);
                RBtn.Attributes.Add("style", "font-family: monospace;font-weight: bold;color: rgb(30, 70, 129);padding:8px;font-size: 14px;");
                tr.Controls.Add(tc); tc.Controls.Add(RBtn); Tmptable.Controls.Add(tr);
            }
        }
        Tmptable.RenderControl(new HtmlTextWriter(new StringWriter(sb)));
        DataTable table = generate();
        DataRow row = table.NewRow();
        row["RESULT"] = sb.ToString();
        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }
}
