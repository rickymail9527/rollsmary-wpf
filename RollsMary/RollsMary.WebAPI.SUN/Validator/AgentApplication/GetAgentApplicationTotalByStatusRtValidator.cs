using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class GetAgentApplicationTotalByStatusRtValidator : AbstractValidator<GetAgentApplicationTotalByStatusRt> {
        private IOptionListService _optionListService;
        public GetAgentApplicationTotalByStatusRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.UserID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid user id.");
        }
    }
}