using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class SetCreditApplicationExaminedRtValidator : AbstractValidator<SetCreditApplicationExaminedRt>
    {
        public SetCreditApplicationExaminedRtValidator()
        {
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r =>r).NotEmpty().Must(CheckRecStatusValid).WithMessage("The status must be APPROVED/REJECTED. If it is REJECTED, please input the examined reason.");
            RuleFor(r => r.ExaminedBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid examinedBy id.");
        }

        private bool CheckRecStatusValid(SetCreditApplicationExaminedRt r)
        {
            return r.RecStatus == CreditApplicationStatus.APPROVED || (r.RecStatus == CreditApplicationStatus.REJECTED && !string.IsNullOrWhiteSpace(r.ExaminedReason));
        }
    }
}