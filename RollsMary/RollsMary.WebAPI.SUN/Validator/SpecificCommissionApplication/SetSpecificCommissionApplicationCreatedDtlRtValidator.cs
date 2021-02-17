using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.SpecificCommissionApplication {
    public class SetSpecificCommissionApplicationCreatedDtlRtValidator : AbstractValidator<SetSpecificCommissionApplicationCreatedDtlRt> {
        private readonly List<OptionView> mainTypeList, currCodeList;
        public SetSpecificCommissionApplicationCreatedDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pCurrCodeList) {
            mainTypeList = pMainTypeList;
            currCodeList = pCurrCodeList;
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main type is not supported.");
            RuleFor(r => r).Must(CheckAppliedAmtValid).WithMessage("For a commission's main type, please provide an applied amount being greater than 0. For the others, please pass null.");
            RuleFor(r => r).NotEmpty().Must(CheckCurrCodeValid).WithMessage("For a commission's main type, please provide a valid curr code. For the others, please pass null.");
            RuleFor(r => r).Must(CheckExtraPointValid).WithMessage("For a conditional main type, please provide an extra point being greater than 0. For the others, please pass null.");
        }

        private bool CheckTypeValid(SetSpecificCommissionApplicationCreatedDtlRt pRt) {
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    return true;
                }
            }
            return false;
        }

        private bool CheckAppliedAmtValid(SetSpecificCommissionApplicationCreatedDtlRt pRt) {
            return !string.IsNullOrEmpty(pRt.MainType) &&
                (Share.Global.Constants.SpecificCommissionApplication.COMMISSION_LIST.Any(mt => pRt.MainType.Equals(mt.ToString())) ?
                    pRt.AppliedAmt != null && pRt.AppliedAmt > 0 :
                    pRt.AppliedAmt == null
                    );
        }

        private bool CheckCurrCodeValid(SetSpecificCommissionApplicationCreatedDtlRt pRt) {
            return !string.IsNullOrEmpty(pRt.MainType) &&
                (Share.Global.Constants.SpecificCommissionApplication.COMMISSION_LIST.Any(mt => pRt.MainType.Equals(mt.ToString())) ?
                    !string.IsNullOrEmpty(pRt.CurrCode) && currCodeList.Any(opt => opt.Key.Equals(pRt.CurrCode)) :
                    string.IsNullOrEmpty(pRt.CurrCode)
                    );
        }

        private bool CheckExtraPointValid(SetSpecificCommissionApplicationCreatedDtlRt pRt) {
            return !string.IsNullOrEmpty(pRt.MainType) &&
                (Share.Global.Constants.SpecificCommissionApplication.CONDITION_LIST.Any(mt => pRt.MainType.Equals(mt.ToString())) ?
                    pRt.ExtraPoint != null && pRt.ExtraPoint > 0 :
                    pRt.ExtraPoint == null
                    );
        }
    }
}