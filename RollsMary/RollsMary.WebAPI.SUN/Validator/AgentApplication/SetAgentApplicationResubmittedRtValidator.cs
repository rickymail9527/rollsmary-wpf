using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class SetAgentApplicationResubmittedRtValidator : AbstractValidator<SetAgentApplicationResubmittedRt> {
        public SetAgentApplicationResubmittedRtValidator(IOptionListService pOptionListService) {
            RuleFor(r => r.RowID).NotNull().GreaterThan(0);
            RuleFor(r => r.AppliedReason).NotEmpty();
            RuleFor(r => r.ResubmittedBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid ResubmittedBy id.");
        }
    }
}