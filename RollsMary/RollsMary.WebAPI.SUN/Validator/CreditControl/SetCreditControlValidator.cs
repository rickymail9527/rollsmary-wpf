using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class SetCreditControlValidator : AbstractValidator<SetCreditControl> {
        public SetCreditControlValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.RecStatus).Must(CheckRecStatusValid).WithMessage("The recStatus is not supported.");
            RuleFor(r => r).Must(CheckUpdatedRecordRecStatus).WithMessage("Terminated records cannot be updated.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusValid).WithMessage("Please input a valid recordState.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusNotDeleted).WithMessage("The recordState cannot be deleted.");
        }

        private bool CheckRecStatusValid(char pRecStatus) {
            return Share.Global.Constants.CreditControl.VALID_STATUS_LIST.Any(opt => (char)opt == pRecStatus);
        }

        private bool CheckUpdatedRecordRecStatus(SetCreditControl r) {
            if (r.RecordState == RecordStatus.UPDATE && r.RecStatus == (char)CreditControlStatus.TERMINATED) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckRecordStatusNotDeleted(RecordStatus pRecordStatus) {
            return pRecordStatus != RecordStatus.DELETE;
        }

        private bool CheckRecordStatusValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}