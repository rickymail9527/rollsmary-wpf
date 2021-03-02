using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;

namespace RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice {
    public class GetNonStandardLossNoticeRtValidator : AbstractValidator<GetNonStandardLossNoticeRt> {
        public GetNonStandardLossNoticeRtValidator() {
            RuleFor(r => r.RowID).GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.UsrRID).GreaterThan(0).WithMessage("Please input a valid user rid.");
        }
    }
}