using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice {
    public class SetNonStandardLossNoticeRtValidator : AbstractValidator<SetNonStandardLossNoticeRt> {
        public SetNonStandardLossNoticeRtValidator() {
            RuleFor(r => r.ExecutedBy).GreaterThan(0);
            RuleFor(r => r).NotEmpty();
            RuleFor(r => r.NonStandardLossNoticeList).NotEmpty();
            RuleFor(r => r).Must(CheckUpdatedRecordCrtBy).WithMessage("For UPDATE/DELETE records, executedBy has to be the crtBy.");
        }

        private bool CheckUpdatedRecordCrtBy(SetNonStandardLossNoticeRt r) {
            if (r.NonStandardLossNoticeList.Any(item => (item.RecordStatus == RecordStatus.UPDATE || item.RecordStatus == RecordStatus.DELETE) && item.CrtBy != r.ExecutedBy)) {
                return false;
            } else {
                return true;
            }
        }
    }
}