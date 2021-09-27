using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class SetAgentApplicationExaminedRtValidator : AbstractValidator<SetAgentApplicationExaminedRt> {
        public SetAgentApplicationExaminedRtValidator() {
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.AppliedReason).Must(CheckOptionalValueValid).WithMessage("Please input the applied reason.");
            RuleFor(r => r.RecStatus).Must(CheckRecStatusValid).WithMessage("The status must be APPROVED/REJECTED.");
            RuleFor(r => r).NotEmpty().Must(CheckExaminedReasonValid).WithMessage("For the status being REJECTED, please input the examined reason.");
            RuleFor(r => r.ExaminedBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid examinedBy id.");
        }

        private bool CheckOptionalValueValid(string pValue) {
            return pValue == null || pValue.Any();
        }

        private bool CheckRecStatusValid(AgentApplicationStatus? pRecStatus) {
            return pRecStatus != null && (pRecStatus == AgentApplicationStatus.APPROVED || pRecStatus == AgentApplicationStatus.REJECTED);
        }

        private bool CheckExaminedReasonValid(SetAgentApplicationExaminedRt r) {
            return r.RecStatus != AgentApplicationStatus.REJECTED || !string.IsNullOrWhiteSpace(r.ExaminedReason);
        }
    }
}