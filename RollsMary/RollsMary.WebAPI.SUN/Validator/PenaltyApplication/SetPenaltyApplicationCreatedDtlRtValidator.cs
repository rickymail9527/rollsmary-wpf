using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.PenaltyApplication {
    public class SetPenaltyApplicationCreatedDtlRtValidator : AbstractValidator<SetPenaltyApplicationCreatedDtlRt> {
        private readonly List<OptionView> mainTypeList, currCodeList;
        public SetPenaltyApplicationCreatedDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pCurrCodeList) {
            mainTypeList = pMainTypeList;
            currCodeList = pCurrCodeList;
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main type is not supported.");
            RuleFor(r => r.AppliedAmt).GreaterThan(0);
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
        }

        private bool CheckTypeValid(SetPenaltyApplicationCreatedDtlRt pRt) {
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    return true;
                }
            }
            return false;
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }
    }
}