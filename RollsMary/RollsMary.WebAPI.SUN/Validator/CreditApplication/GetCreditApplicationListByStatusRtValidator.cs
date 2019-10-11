using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class GetCreditApplicationListByStatusRtValidator : AbstractValidator<GetCreditApplicationListByStatusRt>
    {
        public GetCreditApplicationListByStatusRtValidator()
        {
            RuleFor(r => r.UserID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid user id.");
            RuleFor(r => r.CreditType).Must(CheckCreditTypeValid).WithMessage("The credit type is not supported.");
            RuleFor(r => r.RecStatusKeys).Must(CheckRecStatusKeysValid).WithMessage("There are some rec status keys being not supported.");
            RuleFor(r => r.Page).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page.");
            RuleFor(r => r.PageSize).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page size.");
        }

        private bool CheckCreditTypeValid(string pCreditType)
        {
            return string.IsNullOrWhiteSpace(pCreditType) || Share.Global.OptionLst.CreditTypeLst.Options.Any(opt => opt.Key.Equals(pCreditType));
        }

        private bool CheckRecStatusKeysValid(List<CreditApplicationStatus> pRecStatusKeys)
        {
            return pRecStatusKeys == null || !pRecStatusKeys.Any(pRecStatusKey => pRecStatusKey == CreditApplicationStatus.UNKNOWN);
        }
    }
}