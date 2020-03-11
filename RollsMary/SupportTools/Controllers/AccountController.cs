using System;
using System.Globalization;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using System.Web;
using System.Web.Mvc;
using Microsoft.AspNet.Identity;
using Microsoft.AspNet.Identity.Owin;
using Microsoft.Owin.Security;
using RollexSupportTools.Models;
using RollexSupportTools.Helpers;
using System.Web.Security;
using RollexSupportTools.Helper;
using CarRental.Helpers;
using System.Collections.Generic;

namespace RollexSupportTools.Controllers {
    public class AccountController : Controller {
        private ApplicationSignInManager _signInManager;
        private ApplicationUserManager _userManager;
        private Utils helperUtils;

        private RollexInternalDataContext __rollexInternalDataContext = new RollexInternalDataContext();
        Hash __hash = new Hash(Hash.ServiceProviderEnum.SHA1);


        public AccountController() {
            helperUtils = new Utils();
        }

        public AccountController(ApplicationUserManager userManager, ApplicationSignInManager signInManager) {
            UserManager = userManager;
            SignInManager = signInManager;
        }

        public ApplicationSignInManager SignInManager {
            get {
                return _signInManager ?? HttpContext.GetOwinContext().Get<ApplicationSignInManager>();
            }
            private set {
                _signInManager = value;
            }
        }

        public ApplicationUserManager UserManager {
            get {
                return _userManager ?? HttpContext.GetOwinContext().GetUserManager<ApplicationUserManager>();
            }
            private set {
                _userManager = value;
            }
        }

        //
        // GET: /Account/Login
        [AllowAnonymous]
        public ActionResult Login(string returnUrl) {
            ViewBag.ReturnUrl = returnUrl;
            return View();
        }

        //
        // POST: /Account/Login
        [HttpPost]
        [AllowAnonymous]
        public ActionResult Login(LoginViewModel model, string returnUrl) {
            if (ModelState.IsValid) {
                if (UserLogin(model)) {
                    return RedirectToAction("Index", "Home");
                } else {
                    ModelState.AddModelError("", "The User login name or Password is incorrect.");
                }
            }
            return View(model);

        }

        //
        // GET: /Account/VerifyCode
        [AllowAnonymous]
        public async Task<ActionResult> VerifyCode(string provider, string returnUrl, bool rememberMe) {
            // Require that the user has already logged in via username/password or external login
            if (!await SignInManager.HasBeenVerifiedAsync()) {
                return View("Error");
            }
            return View(new VerifyCodeViewModel { Provider = provider, ReturnUrl = returnUrl, RememberMe = rememberMe });
        }

        //
        // POST: /Account/VerifyCode
        [HttpPost]
        [AllowAnonymous]
        public async Task<ActionResult> VerifyCode(VerifyCodeViewModel model) {
            if (!ModelState.IsValid) {
                return View(model);
            }

            // The following code protects for brute force attacks against the two factor codes. 
            // If a user enters incorrect codes for a specified amount of time then the user account 
            // will be locked out for a specified amount of time. 
            // You can configure the account lockout settings in IdentityConfig
            var result = await SignInManager.TwoFactorSignInAsync(model.Provider, model.Code, isPersistent: model.RememberMe, rememberBrowser: model.RememberBrowser);
            switch (result) {
                case SignInStatus.Success:
                    return RedirectToLocal(model.ReturnUrl);
                case SignInStatus.LockedOut:
                    return View("Lockout");
                case SignInStatus.Failure:
                default:
                    ModelState.AddModelError("", "Invalid code.");
                    return View(model);
            }
        }

        //
        // GET: /Account/Register
        [AllowAnonymous]
        public ActionResult Register() {
            return View(GetDataInitialModel());
        }

        //
        // POST: /Account/Register
        [HttpPost]
        [AllowAnonymous]
        public ActionResult Register(RegisterViewModel model, FormCollection pData) {
            string _wDBlist = ModelState["wDBlist"].Value.AttemptedValue.ToString();

            bool _regSuccess = UserRegister(model, pData, _wDBlist);

            if (_regSuccess) {
                return RedirectToAction("Login", "Account");
            } else {
                ModelState.AddModelError("", "User is exist already.");
            }

            return View(model);
        }

        //
        // GET: /Account/ConfirmEmail
        [AllowAnonymous]
        public async Task<ActionResult> ConfirmEmail(string userId, string code) {
            if (userId == null || code == null) {
                return View("Error");
            }
            var result = await UserManager.ConfirmEmailAsync(userId, code);
            return View(result.Succeeded ? "ConfirmEmail" : "Error");
        }

        //
        // GET: /Account/ForgotPassword
        [AllowAnonymous]
        public ActionResult ForgotPassword() {
            return View();
        }

        //
        // POST: /Account/ForgotPassword
        [HttpPost]
        [AllowAnonymous]
        public async Task<ActionResult> ForgotPassword(ForgotPasswordViewModel model) {
            if (ModelState.IsValid) {
                //var user = await UserManager.FindByNameAsync(model.UserId);
                //if (user == null || !(await UserManager.IsEmailConfirmedAsync(user.Id))) {
                //    // Don't reveal that the user does not exist or is not confirmed
                //    return View("ForgotPasswordConfirmation");
                //}

                //var _user = __rollexInternalDataContext.mUsrs.Single(w => w.wUsrId == model.UserId);
                //if (_user == null) {

                //}

                // For more information on how to enable account confirmation and password reset please visit http://go.microsoft.com/fwlink/?LinkID=320771
                // Send an email with this link
                // string code = await UserManager.GeneratePasswordResetTokenAsync(user.Id);
                // var callbackUrl = Url.Action("ResetPassword", "Account", new { userId = user.Id, code = code }, protocol: Request.Url.Scheme);		
                // await UserManager.SendEmailAsync(user.Id, "Reset Password", "Please reset your password by clicking <a href=\"" + callbackUrl + "\">here</a>");
                // return RedirectToAction("ForgotPasswordConfirmation", "Account");
                return View();
            }

            // If we got this far, something failed, redisplay form
            return View(model);
        }

        //
        // GET: /Account/ForgotPasswordConfirmation
        [AllowAnonymous]
        public ActionResult ForgotPasswordConfirmation() {
            return View();
        }

        //
        // GET: /Account/ResetPassword
        [AllowAnonymous]
        public ActionResult ResetPassword(string code) {
            return code == null ? View("Error") : View();
        }

        //
        // POST: /Account/ResetPassword
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> ResetPassword(ResetPasswordViewModel model) {
            if (!ModelState.IsValid) {
                return View(model);
            }
            //var _user = __rollexInternalDataContext.mUsrs.Where(w => w.wUsrId == model.wUsrId).ToList();

            //if (!_user.Any()) {

            //}

            var user = await UserManager.FindByNameAsync(model.wUsrId);
            if (user == null) {
                // Don't reveal that the user does not exist
                return RedirectToAction("ResetPasswordConfirmation", "Account");
            }
            var result = await UserManager.ResetPasswordAsync(user.Id, model.Code, model.Password);
            if (result.Succeeded) {
                return RedirectToAction("ResetPasswordConfirmation", "Account");
            }
            AddErrors(result);
            return View();
        }

        //
        // GET: /Account/ResetPasswordConfirmation
        [AllowAnonymous]
        public ActionResult ResetPasswordConfirmation() {
            return View();
        }

        //
        // POST: /Account/ExternalLogin
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public ActionResult ExternalLogin(string provider, string returnUrl) {
            // Request a redirect to the external login provider
            return new ChallengeResult(provider, Url.Action("ExternalLoginCallback", "Account", new { ReturnUrl = returnUrl }));
        }

        //
        // GET: /Account/SendCode
        [AllowAnonymous]
        public async Task<ActionResult> SendCode(string returnUrl, bool rememberMe) {
            var userId = await SignInManager.GetVerifiedUserIdAsync();
            if (userId == null) {
                return View("Error");
            }
            var userFactors = await UserManager.GetValidTwoFactorProvidersAsync(userId);
            var factorOptions = userFactors.Select(purpose => new SelectListItem { Text = purpose, Value = purpose }).ToList();
            return View(new SendCodeViewModel { Providers = factorOptions, ReturnUrl = returnUrl, RememberMe = rememberMe });
        }

        //
        // POST: /Account/SendCode
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> SendCode(SendCodeViewModel model) {
            if (!ModelState.IsValid) {
                return View();
            }

            // Generate the token and send it
            if (!await SignInManager.SendTwoFactorCodeAsync(model.SelectedProvider)) {
                return View("Error");
            }
            return RedirectToAction("VerifyCode", new { Provider = model.SelectedProvider, ReturnUrl = model.ReturnUrl, RememberMe = model.RememberMe });
        }

        //
        // GET: /Account/ExternalLoginCallback
        [AllowAnonymous]
        public async Task<ActionResult> ExternalLoginCallback(string returnUrl) {
            var loginInfo = await AuthenticationManager.GetExternalLoginInfoAsync();
            if (loginInfo == null) {
                return RedirectToAction("Login");
            }

            // Sign in the user with this external login provider if the user already has a login
            var result = await SignInManager.ExternalSignInAsync(loginInfo, isPersistent: false);
            switch (result) {
                case SignInStatus.Success:
                    return RedirectToLocal(returnUrl);
                case SignInStatus.LockedOut:
                    return View("Lockout");
                case SignInStatus.RequiresVerification:
                    return RedirectToAction("SendCode", new { ReturnUrl = returnUrl, RememberMe = false });
                case SignInStatus.Failure:
                default:
                    // If the user does not have an account, then prompt the user to create an account
                    ViewBag.ReturnUrl = returnUrl;
                    ViewBag.LoginProvider = loginInfo.Login.LoginProvider;
                    return View("ExternalLoginConfirmation", new ExternalLoginConfirmationViewModel { Email = loginInfo.Email });
            }
        }

        //
        // POST: /Account/ExternalLoginConfirmation
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> ExternalLoginConfirmation(ExternalLoginConfirmationViewModel model, string returnUrl) {
            if (User.Identity.IsAuthenticated) {
                return RedirectToAction("Index", "Manage");
            }

            if (ModelState.IsValid) {
                // Get the information about the user from the external login provider
                var info = await AuthenticationManager.GetExternalLoginInfoAsync();
                if (info == null) {
                    return View("ExternalLoginFailure");
                }
                var user = new ApplicationUser { UserName = model.Email, Email = model.Email };
                var result = await UserManager.CreateAsync(user);
                if (result.Succeeded) {
                    result = await UserManager.AddLoginAsync(user.Id, info.Login);
                    if (result.Succeeded) {
                        await SignInManager.SignInAsync(user, isPersistent: false, rememberBrowser: false);
                        return RedirectToLocal(returnUrl);
                    }
                }
                AddErrors(result);
            }

            ViewBag.ReturnUrl = returnUrl;
            return View(model);
        }

        [HttpGet]
        public ActionResult LogOff(string abc) {
            return View();
        }

        //
        // POST: /Account/LogOff
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult LogOff() {
            //AuthenticationManager.SignOut();
            Session["User"] = null;
            return RedirectToAction("Index", "Home");
        }

        //
        // GET: /Account/ExternalLoginFailure
        [AllowAnonymous]
        public ActionResult ExternalLoginFailure() {
            return View();
        }

        public ActionResult EditUser() {
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            } else {
                return View();
            }
        }

        [HttpPost]
        public ActionResult EditUser(EditUserViewModel pEditUserModel) {
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            } else {
                string _userId = Session["User"].ToString();
                string _password = pEditUserModel.Password;
                string _email = pEditUserModel.Email;

                var _user = __rollexInternalDataContext.mUsrs.Single(w => w.wUsrId == _userId);
                __hash.Salt = "RollexSamLin";
                _user.wPass = __hash.Encrypt(_password);
                _user.wEmail = (string.IsNullOrEmpty(_email)) ? _user.wEmail : _email;
                __rollexInternalDataContext.SubmitChanges();

                return View(pEditUserModel);
            }
        }

        protected override void Dispose(bool disposing) {
            if (disposing) {
                if (_userManager != null) {
                    _userManager.Dispose();
                    _userManager = null;
                }

                if (_signInManager != null) {
                    _signInManager.Dispose();
                    _signInManager = null;
                }
            }

            base.Dispose(disposing);
        }

        #region Helpers
        // Used for XSRF protection when adding external logins
        private const string XsrfKey = "XsrfId";

        private IAuthenticationManager AuthenticationManager {
            get {
                return HttpContext.GetOwinContext().Authentication;
            }
        }

        private void AddErrors(IdentityResult result) {
            foreach (var error in result.Errors) {
                ModelState.AddModelError("", error);
            }
        }

        private ActionResult RedirectToLocal(string returnUrl) {
            if (Url.IsLocalUrl(returnUrl)) {
                return Redirect(returnUrl);
            }
            return RedirectToAction("Index", "Home");
        }

        internal class ChallengeResult : HttpUnauthorizedResult {
            public ChallengeResult(string provider, string redirectUri)
                : this(provider, redirectUri, null) {
            }

            public ChallengeResult(string provider, string redirectUri, string userId) {
                LoginProvider = provider;
                RedirectUri = redirectUri;
                UserId = userId;
            }

            public string LoginProvider { get; set; }
            public string RedirectUri { get; set; }
            public string UserId { get; set; }

            public override void ExecuteResult(ControllerContext context) {
                var properties = new AuthenticationProperties { RedirectUri = RedirectUri };
                if (UserId != null) {
                    properties.Dictionary[XsrfKey] = UserId;
                }
                context.HttpContext.GetOwinContext().Authentication.Challenge(properties, LoginProvider);
            }
        }
        #endregion

        #region Login Function
        public bool UserLogin(LoginViewModel pLoginModel) {
            try {
                bool _loginSuccess = false;

                string _inPutUsrId = pLoginModel.wUsrId;
                string _inPutPass = pLoginModel.Password;
                __hash.Salt = "RollexSamLin";

                var _usrLst = __rollexInternalDataContext.mUsrs.Where(w => w.wUsrId == _inPutUsrId && w.wPass == __hash.Encrypt(_inPutPass) && w.wStatus == "A").ToList();

                if (_usrLst.Any() && _usrLst.Count == 1) {
                    mUsr _user = new mUsr();
                    _user = _usrLst.FirstOrDefault();
                    Session["User"] = _user.wUsrId;
                    Session["UserType"] = _user.wUserType;
                    Session["DBLst"] = _user.wDBLst;
                    _loginSuccess = true;
                } else {
                    _loginSuccess = false;
                }

                //Add function log
                helperUtils.InsertFunctionLog(_inPutUsrId, Utils.FunctionName.LOGIN.ToString(), (_loginSuccess) ? 'S' : 'F', "User Login.", "Rollex_Internal", "v2-DB01", "");

                return _loginSuccess;

            } catch (Exception ex) {
                //Add function log
                helperUtils.InsertFunctionLog(pLoginModel.wUsrId, Utils.FunctionName.LOGIN.ToString(), 'F', "User Login.", "Rollex_Internal", "v2-DB01", ex.Message);
                return false;
            }
        }

        #endregion

        #region Register Function
        public bool UserRegister(RegisterViewModel pModel, FormCollection pData, string pDBList) {
            bool _RegisterSuccess = false;
            string _remark = "User Name : " + pModel.wUsrId;
            string _functionName = Utils.FunctionName.REGISTER.ToString();

            try {
                var _usrLst = __rollexInternalDataContext.mUsrs.Where(w => w.wUsrId.ToUpper().Trim() == helperUtils.StrToUpperAndTrim(pModel.wUsrId));

                if (_usrLst.Any()) {
                    _RegisterSuccess = false;
                } else {
                    __hash.Salt = "RollexSamLin";
                    mUsr _mUsr = new mUsr();
                    _mUsr.wUsrId = pModel.wUsrId;
                    _mUsr.wPass = __hash.Encrypt(pModel.Password);
                    _mUsr.wStatus = "A";
                    _mUsr.wUserType = pData["cbUserType"].ToString();
                    _mUsr.wDBLst = pDBList;

                    _mUsr.wCrtDt = DateTime.Now;
                    _mUsr.wUpdDt = DateTime.Now;

                    __rollexInternalDataContext.mUsrs.InsertOnSubmit(_mUsr);
                    __rollexInternalDataContext.SubmitChanges();

                    helperUtils.InsertFunctionLog("", _functionName, 'S', "Rollex_Internal", "v2-DB01", "User Register", _remark);
                    _RegisterSuccess = true;
                }

                return _RegisterSuccess;

            } catch (Exception ex) {
                helperUtils.InsertFunctionLog("", _functionName, 'F', "Rollex_Internal", "v2-DB01", "User Register", ex.Message);
                return false;
            }

        }

        private RegisterViewModel GetDataInitialModel() {
            RegisterViewModel _viewModel = new RegisterViewModel();

            _viewModel.wDbList = __rollexInternalDataContext.mDBs.ToList();

            return _viewModel;
        }
        #endregion
    }
}