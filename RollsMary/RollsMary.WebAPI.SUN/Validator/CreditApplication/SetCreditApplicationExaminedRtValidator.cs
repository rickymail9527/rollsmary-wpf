using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetCreditApplicationExaminedRtValidator : AbstractValidator<SetCreditApplicationExaminedRt> {
        public SetCreditApplicationExaminedRtValidator() {
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.RecStatus).Must(CheckRecStatusValid).WithMessage("The status must be APPROVED/REJECTED.");
            RuleFor(r => r.AppliedAmt).Must(CheckAppliedAmtValid).WithMessage("The appliedAmt can only be null for not update or a number greater than 0.");
            RuleFor(r => r).NotEmpty().Must(CheckExaminedReasonValid).WithMessage("For the status being REJECTED, please input the examined reason.");
            RuleFor(r => r.ExaminedBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid examinedBy id.");
        }

        private bool CheckRecStatusValid(CreditApplicationStatus? pRecStatus)
        {
            return pRecStatus != null && (pRecStatus == CreditApplicationStatus.APPROVED || pRecStatus == CreditApplicationStatus.REJECTED);
        }

        private bool CheckAppliedAmtValid(decimal? pAppliedAmt)
        {
            return pAppliedAmt == null || pAppliedAmt > 0;
        }
        private bool CheckExaminedReasonValid(SetCreditApplicationExaminedRt r)
        {
            return r.RecStatus != CreditApplicationStatus.REJECTED || !string.IsNullOrWhiteSpace(r.ExaminedReason);
        }
    }
}