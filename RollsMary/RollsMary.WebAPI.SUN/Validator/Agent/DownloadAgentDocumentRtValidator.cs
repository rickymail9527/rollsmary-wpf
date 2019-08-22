using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Validator.Agent
{
    public class DownloadAgentDocumentRtValidator : AbstractValidator<DownloadAgentDocumentRt>
    {
        public DownloadAgentDocumentRtValidator()
        {
            RuleFor(r => r.AgentRowID).NotEmpty();
            RuleFor(r => r.RowID).NotEmpty();
        }
    }
}