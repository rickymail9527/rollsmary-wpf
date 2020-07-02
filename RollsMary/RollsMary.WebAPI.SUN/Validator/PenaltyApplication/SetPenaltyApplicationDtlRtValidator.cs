using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.PenaltyApplication {
    public class SetPenaltyApplicationDtlRtValidator : AbstractValidator<SetPenaltyApplicationDtlRt> {
        private readonly List<OptionView> mainTypeList, currCodeList;
        public SetPenaltyApplicationDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pCurrCodeList) {
            mainTypeList = pMainTypeList;
            currCodeList = pCurrCodeList;
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id has to be inputted with a valid id.");
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main type is not supported.");
            RuleFor(r => r).NotEmpty().Must(CheckSpecialFieldsValid).WithMessage("For recordStatus: INSERT, the applied amount and curr code cannot be null.");
            RuleFor(r => r.AppliedAmt).Must(CheckAppliedAmtValid).WithMessage("The applied amount has to be null or greater than 0.");
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr code is not supported.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetPenaltyApplicationDtlRt pRt) {
            return pRt.RecordState == RecordStatus.INSERT || pRt.RowID > 0;
        }

        private bool CheckTypeValid(SetPenaltyApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.DELETE)
                return true;
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    return true;
                }
            }
            return false;
        }

        private bool CheckSpecialFieldsValid(SetPenaltyApplicationDtlRt pRt) {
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