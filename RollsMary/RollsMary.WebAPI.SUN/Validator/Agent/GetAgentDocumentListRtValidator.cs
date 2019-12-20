using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Validator.Agent
{
    public class GetAgentDocumentListRtValidator : AbstractValidator<GetAgentDocumentListRt>
    {
        private IOptionListService _optionListService;
        public GetAgentDocumentListRtValidator(IOptionListService pOptionListService)
        {
            _optionListService = pOptionListService;
            RuleFor(r => r.AgentRowID).NotEmpty();
            RuleFor(r => r.TypeList).Must(CheckTypeList).WithMessage("There are any invalid types.");
            RuleFor(r => r.Page).GreaterThan(0);
            RuleFor(r => r.PageSize).GreaterThan(0);
        }

        private bool CheckTypeList(string[] typeList)
        {
            if (typeList == null)
                return true;
            var optionList = _optionListService.GetOptionListBy<string>(OptionListKey.DOC_TYPE_AGENTMD);
            return typeList.Distinct().All(r => optionList.Any(opt => opt.Key.Equals(r)));
        }
    }
}