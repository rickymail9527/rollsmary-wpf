using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class GetCreditApplicationTotalByStatusRtValidator : AbstractValidator<GetCreditApplicationTotalByStatusRt>
    {
        public GetCreditApplicationTotalByStatusRtValidator()
        {
            RuleFor(r => r.UserID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid user id.");
            RuleFor(r => r.CreditType).Must(CheckCreditTypeValid).WithMessage("The credit type is not supported.");
        }

        private bool CheckCreditTypeValid(string pCreditType)
        {
            return string.IsNullOrWhiteSpace(pCreditType) || Share.Global.OptionLst.CreditTypeLst.Options.Any(opt => opt.Key.Equals(pCreditType));
        }
    }
}