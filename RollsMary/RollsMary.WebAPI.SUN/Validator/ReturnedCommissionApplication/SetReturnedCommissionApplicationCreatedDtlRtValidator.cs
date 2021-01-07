using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication {
    public class SetReturnedCommissionApplicationCreatedDtlRtValidator : AbstractValidator<SetReturnedCommissionApplicationCreatedDtlRt> {
        private readonly List<OptionView> currCodeList;
        public SetReturnedCommissionApplicationCreatedDtlRtValidator(List<OptionView> pCurrCodeList) {
            currCodeList = pCurrCodeList;
            RuleFor(r => r.AppliedAmt).GreaterThan(0);
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }
    }
}