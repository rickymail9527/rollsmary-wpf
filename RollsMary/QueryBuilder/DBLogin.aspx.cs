using System;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;


namespace QueryBuilder {
    public partial class DBLogin : Page {
        protected void Page_Load(object sender, EventArgs e) {
            //if (Page.User.Identity.IsAuthenticated)
            //    FormsAuthentication.RedirectFromLoginPage(Page.User.Identity.Name, LoginControl.RememberMeSet);



        }
        protected void LoginControl_Authenticate(object sender, AuthenticateEventArgs e) {

            bool authenticated = this.ValidateCredentials(LoginControl.UserName, LoginControl.Password);

            if (authenticated) {
                Session["LoginType"] = "DB";
                //Session["DBLoginUser"] = LoginControl.UserName;
                string sDBUserName = LoginControl.UserName;
                Session["DBLoginUser"] = Class.CryptoGraphy.EncryptPlainTextToCipherText(sDBUserName);
                string sPassword = LoginControl.Password;
                Session["DBLoginPassword"] = Class.CryptoGraphy.EncryptPlainTextToCipherText(sPassword);

                FormsAuthentication.RedirectFromLoginPage(LoginControl.UserName, LoginControl.RememberMeSet);
            }


        }

        private bool ValidateCredentials(string sUserName, string sPassword) {
            //Windows Login

            string ConnectionString = String.Format(System.Configuration.ConfigurationManager.
                 ConnectionStrings["TestDBLoginConnection"].ConnectionString, sUserName, sPassword);
            try {
                SqlConnection conn = new SqlConnection(ConnectionString);
                conn.Open();
                conn.Close();
            } catch (Exception ex) {
                //lblError.Text = ex.Message;
                return false;
            }

            return true;
        }



    }
}