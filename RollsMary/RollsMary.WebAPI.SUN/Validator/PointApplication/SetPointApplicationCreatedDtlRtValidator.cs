using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.PointApplication {
    public class SetPointApplicationCreatedDtlRtValidator : AbstractValidator<SetPointApplicationCreatedDtlRt> {
        private readonly List<OptionView> mainTypeList, subTypeList;
        private readonly CultureInfo ci;
        public SetPointApplicationCreatedDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pSubTypeList, CultureInfo pCI) {
            mainTypeList = pMainTypeList;
            subTypeList = pSubTypeList;
            ci = pCI;
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main/sub type is not supported.");
            RuleFor(r => r).NotEmpty().Must(CheckPeriodValid).WithMessage("The period format has to be [yyyy/MM].");
        }

        private bool CheckTypeValid(SetPointApplicationCreatedDtlRt pRt) {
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

        private bool CheckPeriodValid(SetPointApplicationCreatedDtlRt pRt) {
            DateTime periodInDate;
            return !string.IsNullOrEmpty(pRt.Period) && DateTime.TryParseExact(pRt.Period, ConstantString.STR_DATE_YEARMTH, ci, DateTimeStyles.None, out periodInDate);
        }
    }
}