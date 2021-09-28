using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Validator.ShareApplication {
    public class SetShareApplicationCreatedDtlRtValidator : AbstractValidator<SetShareApplicationCreatedDtlRt> {
        private readonly List<OptionView> mainTypeList;
        public SetShareApplicationCreatedDtlRtValidator(List<OptionView> pMainTypeList) {
            mainTypeList = pMainTypeList;
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main type is not supported.");
            RuleFor(r => r.Quantity).GreaterThan(0);
        }

        private bool CheckTypeValid(SetShareApplicationCreatedDtlRt pRt) {
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    return true;
                }
            }
            return false;
        }
    }
}