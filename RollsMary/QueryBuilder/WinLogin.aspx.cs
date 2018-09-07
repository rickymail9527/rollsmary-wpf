using System;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;


namespace QueryBuilder {
    public partial class WinLogin : Page {
        protected void Page_Load(object sender, EventArgs e) {

            if (Page.User.Identity.IsAuthenticated) {
                Session["LoginType"] = "Windows";
                FormsAuthentication.RedirectFromLoginPage(Page.User.Identity.Name, false);
            } else {
                lblError.Text = "Please check IIS windows authentication setting or you have no permission to access Query Builder.";
            }
        }

        protected void LoginControl_Authenticate(object sender, AuthenticateEventArgs e) {

            //FormsAuthentication.RedirectFromLoginPage(LoginControl.UserName, LoginControl.RememberMeSet);


            //string sEnterUserName = LoginControl.UserName;
            //string[] sArrayEnterUserName = sEnterUserName.Split('\\');
            //bool isValid;
            //string sDomain;
            //string sUser;
            //if (sArrayEnterUserName.Length == 1) {
            //    using (PrincipalContext pc = new PrincipalContext(ContextType.Machine, "")) {
            //        // validate the credentials
            //        isValid = pc.ValidateCredentials(LoginControl.UserName, LoginControl.Password);
            //    }
            //} else if (sArrayEnterUserName.Length == 2) {
            //    sDomain = sArrayEnterUserName[0];
            //    sUser = sArrayEnterUserName[1];
            //    using (PrincipalContext pc = new PrincipalContext(ContextType.Domain, sDomain)) {
            //        // validate the credentials
            //        isValid = pc.ValidateCredentials(sUser, LoginControl.Password);
            //    }
            //} else {
            //    isValid = false;
            //}

            //if (isValid)


            //    bool authenticated = this.ValidateCredentials(LoginControl.UserName, LoginControl.Password);
            //if (authenticated) {
            //    Session["DBLoginUser"] = LoginControl.UserName;
            //    Session["DBLoginPassword"] = LoginControl.Password;
            //    FormsAuthentication.RedirectFromLoginPage(LoginControl.UserName, LoginControl.RememberMeSet);

        }

    }
}