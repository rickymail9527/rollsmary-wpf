using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class GetAgentApplicationListByStatusRtValidator : AbstractValidator<GetAgentApplicationListByStatusRt> {
        private IOptionListService _optionListService;
        public GetAgentApplicationListByStatusRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.UserID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid user id.");
            RuleFor(r => r.RecStatusKeys).Must(CheckRecStatusKeysValid).WithMessage("There are some rec status keys being not supported.");
            RuleFor(r => r.Page).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page.");
            RuleFor(r => r.PageSize).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page size.");
        }

        private bool CheckRecStatusKeysValid(List<AgentApplicationStatus> pRecStatusKeys) {
            return pRecStatusKeys == null || !pRecStatusKeys.Any(pRecStatusKey => pRecStatusKey == AgentApplicationStatus.UNKNOWN);
        }
    }
}