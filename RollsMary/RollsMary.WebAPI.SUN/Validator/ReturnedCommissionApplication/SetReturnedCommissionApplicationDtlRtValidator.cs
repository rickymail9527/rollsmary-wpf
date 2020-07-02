using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication {
    public class SetReturnedCommissionApplicationDtlRtValidator : AbstractValidator<SetReturnedCommissionApplicationDtlRt> {
        private readonly List<OptionView> currCodeList;
        public SetReturnedCommissionApplicationDtlRtValidator(List<OptionView> pCurrCodeList) {
            currCodeList = pCurrCodeList;
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id has to be inputted with a valid id.");
            RuleFor(r => r).NotEmpty().Must(CheckSpecialFieldsValid).WithMessage("For recordStatus: INSERT, the applied amount and curr code cannot be null.");
            RuleFor(r => r.AppliedAmt).Must(CheckAppliedAmtValid).WithMessage("The applied amount has to be null or greater than 0.");
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetReturnedCommissionApplicationDtlRt pRt) {
            return pRt.RecordState == RecordStatus.INSERT || pRt.RowID > 0;
        }

        private bool CheckSpecialFieldsValid(SetReturnedCommissionApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.INSERT && (pRt.AppliedAmt == null || string.IsNullOrEmpty(pRt.CurrCode))) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckAppliedAmtValid(decimal? pAppliedAmt) {
            return pAppliedAmt == null || pAppliedAmt > 0;
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}