using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Validator.Agent
{
    public class GetAgentRtValidator : AbstractValidator<GetAgentRt>
    {
        public GetAgentRtValidator()
        {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}