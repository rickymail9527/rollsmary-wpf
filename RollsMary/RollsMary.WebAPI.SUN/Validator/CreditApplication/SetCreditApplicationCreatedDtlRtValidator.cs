using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetCreditApplicationCreatedDtlRtValidator : AbstractValidator<SetCreditApplicationCreatedDtlRt> {
        private readonly List<OptionView> mainTypeList, subTypeList;
        public SetCreditApplicationCreatedDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pSubTypeList) {
            mainTypeList = pMainTypeList;
            subTypeList = pSubTypeList;
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main/sub type is not supported.");
        }

        private bool CheckTypeValid(SetCreditApplicationCreatedDtlRt pRt) {
            bool isMainTypeFound;
            bool isSubTypeRequired;
            if (subTypeList == null || !subTypeList.Any()) {
                isSubTypeRequired = false;
            } else {
                isSubTypeRequired = true;
            }
            isMainTypeFound = false;
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    isMainTypeFound = true;
                }
            }
            if (!isMainTypeFound || (!isSubTypeRequired && !string.IsNullOrEmpty(pRt.SubType)) || (isSubTypeRequired && !subTypeList.Any(st => pRt.SubType != null && st.Key.Equals(pRt.SubType)))) {
                return false;
            }
            return true;
        }
    }
}