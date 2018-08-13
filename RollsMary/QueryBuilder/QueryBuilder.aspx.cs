using DevExpress.DataAccess.ConnectionParameters;
using DevExpress.XtraReports.Web;
using System;
using System.Web.Security;
using System.Web.UI;

namespace QueryBuilder {
    public partial class QueryBuilder : Page {
        protected void Page_Load(object sender, EventArgs e) {
            //txtSQL.AutoPostBack = true;
            //query.Visible = true;
            if (!IsPostBack && !IsCallback) {
                if (!Page.User.Identity.IsAuthenticated || Session["LoginType"] == null) {
                    FormsAuthentication.RedirectToLoginPage();
                    return;
                }


                // Reset Session to empty
                //lblUser.Text = Page.User.Identity.Name;
                Session["selectCommand"] = "";
                if (Session["LoginType"].ToString() == "DB") {

                    string sDBUserNameEncrypted = Session["DBLoginUser"].ToString();
                    string sDBUserName = Class.CryptoGraphy.DecryptCipherTextToPlainText(sDBUserNameEncrypted);
                    lblUser.Text = sDBUserName;


                    // Change connection string here if needed for windows login
                    string sPasswordEncrypted = Session["DBLoginPassword"].ToString();
                    string sPassword = Class.CryptoGraphy.DecryptCipherTextToPlainText(sPasswordEncrypted);

                    string ConnectionString = String.Format(System.Configuration.ConfigurationManager.
                   ConnectionStrings["TestDBLoginConnection"].ConnectionString, sDBUserName, sPassword);
                    System.Data.SqlClient.SqlConnectionStringBuilder builder = new System.Data.SqlClient.SqlConnectionStringBuilder(ConnectionString);

                    string server = builder.DataSource;
                    string database = builder.InitialCatalog;

                    DevExpress.DataAccess.Sql.SqlDataSource source = new DevExpress.DataAccess.Sql.SqlDataSource(new MsSqlConnectionParameters(server, database, sDBUserName, sPassword, MsSqlAuthorizationType.SqlServer));

                    qbCreateQuery.OpenConnection(source.ConnectionParameters);

                } else {
                    if (!Page.User.Identity.IsAuthenticated)
                        FormsAuthentication.RedirectToLoginPage();
                    else {
                        lblUser.Text = Page.User.Identity.Name;
                        // Change connection string here if needed for windows login
                        qbCreateQuery.OpenConnection("TestWinLoginConnection");
                    }
                }

                ClientScriptManager cm = Page.ClientScript;
                String cbReference = cm.GetCallbackEventReference(this, "arg",
                    "ReceiveServerData", "context");
                String callbackScript = "function CallServer(arg, context) {" +
                    cbReference + "; }";
                cm.RegisterClientScriptBlock(this.GetType(),
                    "CallServer", callbackScript, true);
            }
        }


        public void RaiseCallbackEvent(String eventArgument) {

            //if (eventArgument == "getquery")
            //__CallBackResult = Session["query"];
        }

        public string GetCallbackResult() {
            string sReturn = Session["query"].ToString();
            Session.Remove("query");
            return sReturn;
        }

        protected void queryBuilder_OnSaveQuery(object sender, SaveQueryEventArgs e) {
            //qbCreateQuery.JSProperties.Add("cpQuery", e.SelectStatement);
            Session["query"] = e.SelectStatement;
        }

        protected void btnLogout_Click(object sender, EventArgs e) {
            Session["LoginType"] = null;
            Session["DBLoginUser"] = null;
            Session["DBLoginPassword"] = null;
            //FormsAuthentication.
            FormsAuthentication.SignOut();
            FormsAuthentication.RedirectToLoginPage();
        }
    }
}