using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.SpecificCommissionApplication {
    public class SetSpecificCommissionApplicationDtlRtValidator : AbstractValidator<SetSpecificCommissionApplicationDtlRt> {
        private readonly List<OptionView> mainTypeList, currCodeList;
        public SetSpecificCommissionApplicationDtlRtValidator(List<OptionView> pMainTypeList, List<OptionView> pCurrCodeList) {
            mainTypeList = pMainTypeList;
            currCodeList = pCurrCodeList;
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id has to be inputted with a valid id.");
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main type is not supported.");
            RuleFor(r => r).NotEmpty().Must(CheckSpecialFieldsValid).WithMessage("For recordStatus: INSERT, the [applied amount and curr code](non-conditional main types)/[extra point](conditional main types) cannot be null.");
            RuleFor(r => r).NotEmpty().Must(CheckAppliedAmtValid).WithMessage("For non-conditional main types, the applied amount in dtl has to be greater than 0. For the other main types, the applied amount has to be null.");
            RuleFor(r => r).NotEmpty().Must(CheckCurrCodeValid).WithMessage("For non-conditional main types, there are some invalid currCodes. For the other main types, the currCode has to be null.");
            RuleFor(r => r).NotEmpty().Must(CheckExtraPointValid).WithMessage("For conditional main types, the extra point in dtl has to be greater than 0. For the other main types, the extra point has to be null.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetSpecificCommissionApplicationDtlRt pRt) {
            return pRt.RecordState == RecordStatus.INSERT || pRt.RowID > 0;
        }

        private bool CheckTypeValid(SetSpecificCommissionApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.DELETE)
                return true;
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    return true;
                }
            }
            return false;
        }

        private bool CheckSpecialFieldsValid(SetSpecificCommissionApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.INSERT && !string.IsNullOrEmpty(pRt.MainType) &&
                (Share.Global.Constants.SpecificCommissionApplication.COMMISSION_LIST.Any(mt => pRt.MainType.Equals(mt.ToString())) ?
                    pRt.AppliedAmt == null || string.IsNullOrEmpty(pRt.CurrCode) :
                    pRt.ExtraPoint == null)) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckAppliedAmtValid(SetSpecificCommissionApplicationDtlRt pRt) {
            return pRt.AppliedAmt == null || (!string.IsNullOrEmpty(pRt.MainType) &&
                Share.Global.Constants.SpecificCommissionApplication.COMMISSION_LIST.Any(mt => pRt.MainType.Equals(mt.ToString())) &&
                    pRt.AppliedAmt > 0);
        }

        private bool CheckCurrCodeValid(SetSpecificCommissionApplicationDtlRt pRt) {
            return !string.IsNullOrEmpty(pRt.MainType) &&
                    (Share.Global.Constants.SpecificCommissionApplication.COMMISSION_LIST.Any(mt => pRt.MainType.Equals(mt.ToString())) ?
                        pRt.CurrCode == null || currCodeList.Any(opt => opt.Key.Equals(pRt.CurrCode)) :
                        string.IsNullOrEmpty(pRt.CurrCode)
                        );
        }

        private bool CheckExtraPointValid(SetSpecificCommissionApplicationDtlRt pRt) {
            return pRt.ExtraPoint == null || (!string.IsNullOrEmpty(pRt.MainType) &&
                Share.Global.Constants.SpecificCommissionApplication.CONDITION_LIST.Any(mt => pRt.MainType.Equals(mt.ToString())) &&
                    pRt.ExtraPoint > 0);
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}