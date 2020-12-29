using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.PointApplication {
    public class SetPointApplicationDtlRtValidator : AbstractValidator<SetPointApplicationDtlRt> {
        private readonly List<OptionView> mainTypeList, subTypeList;
        private readonly CultureInfo ci;
        public SetPointApplicationDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pSubTypeList, CultureInfo pCI) {
            mainTypeList = pMainTypeList;
            subTypeList = pSubTypeList;
            ci = pCI;
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id has to be inputted with a valid id.");
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main/sub type is not supported.");
            RuleFor(r => r).NotEmpty().Must(CheckSpecialFieldsValid).WithMessage("For recordStatus: INSERT, the period format has to be [yyyy/MM].");
            RuleFor(r => r).NotEmpty().Must(CheckPeriodValid).WithMessage("The period format has to be null or [yyyy/MM].");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetPointApplicationDtlRt pRt) {
            return pRt.RecordState == RecordStatus.INSERT || pRt.RowID > 0;
        }

        private bool CheckTypeValid(SetPointApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.DELETE)
                return true;
            bool isMainTypeFound = false;
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    isMainTypeFound = true;
                    break;
                }
            }
            bool isSubTypeEmpty = string.IsNullOrEmpty(pRt.SubType);
            if (!isMainTypeFound || (pRt.RecordState == RecordStatus.INSERT && isSubTypeEmpty) || (!isSubTypeEmpty && !subTypeList.Any(st => st.Key.Equals(pRt.SubType)))) {//null=the original value
                return false;
            }
            return true;
        }

        private bool CheckSpecialFieldsValid(SetPointApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.INSERT && string.IsNullOrEmpty(pRt.Period)) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckPeriodValid(SetPointApplicationDtlRt pRt) {
            DateTime periodInDate;
            return pRt.Period == null || DateTime.TryParseExact(pRt.Period, ConstantString.STR_DATE_YEARMTH, ci, DateTimeStyles.None, out periodInDate);
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordState) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordState);
        }
    }
}