using RollexSupportTools.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace RollexSupportTools.Models {

    public class ExternalLoginConfirmationViewModel {
        [Required]
        [Display(Name = "txtEmail", ResourceType = typeof(Resources.Lang))]
        public string Email { get; set; }
    }

    public class ExternalLoginListViewModel {
        public string ReturnUrl { get; set; }
    }

    public class SendCodeViewModel {
        public string SelectedProvider { get; set; }
        public ICollection<System.Web.Mvc.SelectListItem> Providers { get; set; }
        public string ReturnUrl { get; set; }
        public bool RememberMe { get; set; }
    }

    public class VerifyCodeViewModel {
        [Required]
        public string Provider { get; set; }

        [Required]
        [Display(Name = "Code")]
        public string Code { get; set; }
        public string ReturnUrl { get; set; }

        [Display(Name = "Remember this browser?")]
        public bool RememberBrowser { get; set; }

        public bool RememberMe { get; set; }
    }

    public class ForgotViewModel {
        [Required]
        [Display(Name = "Email")]
        public string Email { get; set; }
    }

    public class LoginViewModel {
        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtUserLoginName", ResourceType = typeof(Resources.Lang))]
        public string wUsrId { get; set; }

        [Required]
        [DataType(DataType.Password)]
        [Display(Name = "txtPassword", ResourceType = typeof(Resources.Lang))]
        public string Password { get; set; }

        [Display(Name = "Remember me?")]
        public bool RememberMe { get; set; }
    }

    public class RegisterViewModel {
        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtUserLoginName", ResourceType = typeof(Resources.Lang))]
        public string wUsrId { get; set; }

        [Required]
        [StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        [Display(Name = "txtPassword", ResourceType = typeof(Resources.Lang))]
        public string Password { get; set; }

        [DataType(DataType.Password)]
        [Display(Name = "txtConfirmPassword", ResourceType = typeof(Resources.Lang))]
        [Compare("Password", ErrorMessage = "The password and confirmation password do not match.")]
        public string ConfirmPassword { get; set; }

        [DataType(DataType.Text)]
        [Display(Name = "txtCName", ResourceType = typeof(Resources.Lang))]
        public string wCName { get; set; }

        [DataType(DataType.Text)]
        [Display(Name = "txtEName", ResourceType = typeof(Resources.Lang))]
        public string wName { get; set; }

        [EmailAddress]
        [Display(Name = "txtEmail", ResourceType = typeof(Resources.Lang))]
        public string Email { get; set; }

        [DataType(DataType.Text)]
        [Display(Name = "Status")]
        public string wStatus { get; set; }

        [DataType(DataType.DateTime)]
        [Display(Name = "Last Login DateTime")]
        public DateTime? wLstLogin { get; set; }

        [DataType(DataType.DateTime)]
        [Display(Name = "Last Login Fail DateTime")]
        public DateTime? wLstFailed { get; set; }

        [Display(Name = "Fail Count")]
        public int wFailCnt { get; set; }

        [Display(Name = "Create by")]
        public int wCrtBy { get; set; }

        [DataType(DataType.DateTime)]
        [Display(Name = "Create User DateTime")]
        public DateTime? wCrtDt { get; set; }

        [DataType(DataType.DateTime)]
        [Display(Name = "Terminate User DateTime")]
        public DateTime? wTerminationDate { get; set; }

        [DataType(DataType.DateTime)]
        [Display(Name = "User Account Expiry DateTime")]
        public DateTime? wACExpiryDate { get; set; }

        [DataType(DataType.DateTime)]
        [Display(Name = "User Password Expiry DateTime")]
        public DateTime? wPwdExpiryDate { get; set; }

        [Display(Name = "Update by")]
        public int wUpdBy { get; set; }

        [DataType(DataType.DateTime)]
        [Display(Name = "Update DateTime")]
        public DateTime? wUpdDt { get; set; }

        [Display(Name = "txtDBList", ResourceType = typeof(Resources.Lang))]
        public List<mDB> wDbList { get; set; }
    }

    public class ResetPasswordViewModel {
        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "User Login Name")]
        public string wUsrId { get; set; }

        [Required]
        [StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        [Display(Name = "Password")]
        public string Password { get; set; }

        [DataType(DataType.Password)]
        [Display(Name = "Confirm password")]
        [Compare("Password", ErrorMessage = "The password and confirmation password do not match.")]
        public string ConfirmPassword { get; set; }

        public string Code { get; set; }
    }

    public class EditUserViewModel {
        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "User Login Name")]
        public string wUsrId { get; set; }

        [Required]
        [StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        [Display(Name = "txtChangePassword", ResourceType = typeof(Resources.Lang))]
        public string Password { get; set; }

        [DataType(DataType.Password)]
        [Display(Name = "txtConfirmPassword", ResourceType = typeof(Resources.Lang))]
        [Compare("Password", ErrorMessage = "The password and confirmation password do not match.")]
        public string ConfirmPassword { get; set; }

        [EmailAddress]
        [Display(Name = "txtEmail", ResourceType = typeof(Resources.Lang))]
        public string Email { get; set; }

    }

    public class ForgotPasswordViewModel {
        [Required]
        [EmailAddress]
        [Display(Name = "User Id ")]
        public string UserId { get; set; }
    }
}
