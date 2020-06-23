using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class SetAgentApplicationCreatedRtValidator : AbstractValidator<SetAgentApplicationCreatedRt> {
        private IOptionListService _optionListService;
        public SetAgentApplicationCreatedRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.AgentCodeIn).Must(CheckStringValueValid).WithMessage("Please input a valid agentCodeIn");
            RuleFor(r => r.AppliedReason).Must(CheckStringValueValid).WithMessage("Please input the applied reason.");
            RuleFor(r => r.CreatedBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid createdBy id.");

        }

        private bool CheckStringValueValid(string pValue) {
            return !string.IsNullOrWhiteSpace(pValue);
        }


    }
}