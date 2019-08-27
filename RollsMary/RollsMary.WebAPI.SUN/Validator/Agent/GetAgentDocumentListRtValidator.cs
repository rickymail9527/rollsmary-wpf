using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Validator.Agent
{
    public class GetAgentDocumentListRtValidator : AbstractValidator<GetAgentDocumentListRt>
    {
        public GetAgentDocumentListRtValidator()
        {
            RuleFor(r => r.AgentRowID).NotEmpty();
            RuleFor(r => r.TypeList).Must(CheckTypeList).WithMessage("There are any invalid types.");
            RuleFor(r => r.Page).GreaterThan(0);
            RuleFor(r => r.PageSize).GreaterThan(0);
        }

        private bool CheckTypeList(string[] typeList)
        {
            return typeList == null || typeList.All(r => CreditApplicationDocumentType.TYPE_LIST.Any(t => t.Equals(r)));
        }
    }
}