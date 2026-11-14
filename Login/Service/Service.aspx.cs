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
using System.DirectoryServices;
using System.Security.Cryptography.X509Certificates;
using System.DirectoryServices.Protocols;
using System.Data.SqlClient;
using System.DirectoryServices.ActiveDirectory;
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

            case "CHECKUSER":
                data = CheckUser();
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
    private string ValidateActiveDirectoryLogin(string Username, string Password)
    {
        string Success = "FALSE";
        DataSet config = new DataSet();
        config = DataAccess.getRecords("SP_GETDOMAINNAME");
        string Domain = config.Tables[0].Rows[0]["DOMAINNAME"].ToString();
        DirectoryEntry Entry = new DirectoryEntry(Domain);
        Entry.AuthenticationType = AuthenticationTypes.SecureSocketsLayer;
        string strSearch = "sAMAccountName" + "=" + Username;
        Entry.Username = Username;
        Entry.Password = Password;
        DirectorySearcher Searcher = new DirectorySearcher(Entry, strSearch);
        Searcher.SearchScope = System.DirectoryServices.SearchScope.Subtree;

        try
        {
            SearchResult Results = Searcher.FindOne();
            if (Results != null)
            {
                DirectoryEntry dsresult = Results.GetDirectoryEntry();
                string displayname = ((dsresult.Properties.Contains("displayname")) ? dsresult.Properties["displayname"][0].ToString() : dsresult.Properties["givenname"][0].ToString());

                Success = displayname;

            }
        }
        catch (Exception ex1)
        {
            DataAccess.InsertError(ex1.Message, "LDAPFAIL");
        }
        return Success;
    }

    private DataSet CheckUser()
    {

        string UserName = (string.IsNullOrEmpty(Request.QueryString["USERNAME"])) ? "" : Request.QueryString["USERNAME"].ToString(),
            pWord = (string.IsNullOrEmpty(Request.QueryString["PWD"])) ? "" : Request.QueryString["PWD"].ToString(),
            pHIS = (string.IsNullOrEmpty(Request.QueryString["PWD"])) ? "" : Request.QueryString["PWD"].ToString();
        UserName = AESEncrytDecry.DecryptStringAES(UserName); pWord = AESEncrytDecry.DecryptStringAES(pWord); pHIS = AESEncrytDecry.DecryptStringAES(pHIS);
        DataRow dataRow = DataAccess.CheckUserNew(UserName.Trim(), pWord.Trim());
        string Result = dataRow["RESULT"].ToString(),
               AuthType = dataRow["AUTHTYPE"].ToString(),
             //Url = ConfigurationManager.AppSettings["HISLogin"].ToString() + UserName + "&password=" + pHIS,
             HISName = string.Empty;
        DataTable table = generate();
        DataRow row = table.NewRow();

        switch (AuthType)
        {

            case "DNE":
                row["RESULT"] = "FALSE";
                break;
            case "LDAP":
                string CN = dataRow["CN"].ToString(),MId = dataRow["MID"].ToString();
                HISName = checkLDAP(CN, pHIS, Result);
                if (HISName == "FALSE")
                    row["RESULT"] = "FALSE";
                else
                    row["RESULT"] = DataAccess.CheckHISUser(HISName.Trim(), pWord.Trim(), MId.Trim());
                break;
            case "PH":
                row["RESULT"] = Result;
                break;
        }

        table.Rows.Add(row);
        DataSet DS = new DataSet(); DS.Tables.Add(table);
        return DS;
    }

    private string checkLDAP(string Username, string Password, string UserDN)
    {

        string Success = "FALSE", displayname = string.Empty;
        string Lserver = ConfigurationManager.AppSettings["LServer"].ToString();
        SearchResponse response;
        SearchRequest searchRequest;
        searchRequest = new SearchRequest(UserDN, "cn=" + Username, System.DirectoryServices.Protocols.SearchScope.Subtree, new string[] { "displayname", "givenname", "dn", "sn" });
        LdapDirectoryIdentifier lid = new LdapDirectoryIdentifier(Lserver, 636);

        try
        {

            NetworkCredential cred = new NetworkCredential(UserDN, Password);

            using (LdapConnection connection = new LdapConnection(lid))
            {
                connection.SessionOptions.ProtocolVersion = 3;
                connection.SessionOptions.SecureSocketLayer = true;
                connection.SessionOptions.VerifyServerCertificate = new VerifyServerCertificateCallback((con, cer) => true);
                connection.AuthType = AuthType.Basic;
                connection.Bind(cred); response = (SearchResponse)connection.SendRequest(searchRequest);
                if (response.Entries.Count > 0)
                {
                    SearchResultEntry result = response.Entries[0];
                    //string Value = string.Empty;

                    //foreach (var value in result.Attributes)
                    //    Value += value.ToString();

                    UserDN = result.DistinguishedName; displayname = ((result.Attributes.Contains("displayname")) ? result.Attributes["displayname"][0].ToString() : result.Attributes["givenname"][0].ToString());
                    Success = displayname;
                }
            }

        }
        catch (LdapException ex1)
        {
            DataAccess.InsertError(ex1.Message + ", Inner Exception - " + ex1.InnerException + ", Server Err. Msg - " + ex1.ServerErrorMessage + ", Error Code -" + ex1.ErrorCode, "LDAPFAIL");
        }
        return Success;
    }

    private bool ServerCallback(LdapConnection connection, X509Certificate certificate)
    {
        throw new NotImplementedException();
    }
    public string CheckHIS(string url)
    {
        WebClient client = new WebClient();
        string json = client.DownloadString(url);
        var jss = new JavaScriptSerializer();
        Dictionary<string, string> sData = jss.Deserialize<Dictionary<string, string>>(json);

        return ((sData["auth"].ToString() == "Yes") ? sData["userName"].ToString() : "FALSE");
        //string _Name = sData["Name"].ToString();
        //string _Subject = sData["Subject"].ToString();
        //string _Email = sData["Email"].ToString();
        //string _Details = sData["Details"].ToString();
        //HttpWebRequest request = (HttpWebRequest)WebRequest.Create(url);
        //request.Method = "POST";
        //HttpWebResponse response = (HttpWebResponse)request.GetResponse();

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
}