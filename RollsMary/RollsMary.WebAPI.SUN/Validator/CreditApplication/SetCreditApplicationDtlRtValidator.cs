using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetCreditApplicationDtlRtValidator : AbstractValidator<SetCreditApplicationDtlRt> {
        private readonly List<OptionView> mainTypeList, subTypeList;
        public SetCreditApplicationDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pSubTypeList) {
            mainTypeList = pMainTypeList;
            subTypeList = pSubTypeList;
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id has to be inputted with a valid id.");
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main/sub type is not supported.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetCreditApplicationDtlRt pRt) {
            return pRt.RecordState == RecordStatus.INSERT || pRt.RowID > 0;
        }

        private bool CheckTypeValid(SetCreditApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.DELETE)
                return true;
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
                    break;
                }
            }
            bool isSubTypeEmpty = string.IsNullOrEmpty(pRt.SubType);
            if (!isMainTypeFound || (!isSubTypeRequired && !isSubTypeEmpty) || (pRt.RecordState == RecordStatus.INSERT && isSubTypeRequired && isSubTypeEmpty) || (!isSubTypeEmpty && !subTypeList.Any(st => st.Key.Equals(pRt.SubType)))) {//null=the original value
                return false;
            }
            return true;
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordState) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordState);
        }
    }
}