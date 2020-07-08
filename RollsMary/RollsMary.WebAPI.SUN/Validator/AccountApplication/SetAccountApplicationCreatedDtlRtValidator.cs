using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AccountApplication {
    public class SetAccountApplicationCreatedDtlRtValidator : AbstractValidator<SetAccountApplicationCreatedDtlRt> {
        private readonly List<OptionView> mainTypeList, subTypeList;
        public SetAccountApplicationCreatedDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pSubTypeList) {
            mainTypeList = pMainTypeList;
            subTypeList = pSubTypeList;
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main/sub type is not supported.");
        }

        private bool CheckTypeValid(SetAccountApplicationCreatedDtlRt pRt) {
            bool isMainTypeFound = false;
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    isMainTypeFound = true;
                    break;
                }
            }
            if (!isMainTypeFound || string.IsNullOrEmpty(pRt.SubType) || !subTypeList.Any(st => st.Key.Equals(pRt.SubType))) {
                return false;
            }
            return true;
        }
    }
}