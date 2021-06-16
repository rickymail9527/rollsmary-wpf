using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.ShareApplication {
    public class SetShareApplicationDtlRtValidator : AbstractValidator<SetShareApplicationDtlRt> {
        private readonly List<OptionView> mainTypeList;
        public SetShareApplicationDtlRtValidator(List<OptionView> pMainTypeList) {
            mainTypeList = pMainTypeList;
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id has to be inputted with a valid id.");
            RuleFor(r => r).NotEmpty().Must(CheckTypeValid).WithMessage("The main type is not supported.");
            RuleFor(r => r).NotEmpty().Must(CheckSpecialFieldsValid).WithMessage("For recordStatus: INSERT, the quantity cannot be null.");
            RuleFor(r => r.Quantity).Must(CheckQuantityValid).WithMessage("The quantity has to be null or greater than 0.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetShareApplicationDtlRt pRt) {
            return pRt.RecordState == RecordStatus.INSERT || pRt.RowID > 0;
        }

        private bool CheckTypeValid(SetShareApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.DELETE)
                return true;
            foreach (var mt in mainTypeList) {
                if (pRt.MainType != null && pRt.MainType.Equals(mt.Key)) {
                    return true;
                }
            }
            return false;
        }

        private bool CheckSpecialFieldsValid(SetShareApplicationDtlRt pRt) {
            if (pRt.RecordState == RecordStatus.INSERT && pRt.Quantity == null) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckQuantityValid(int? pQuantity) {
            return pQuantity == null || pQuantity > 0;
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}