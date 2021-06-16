using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Validator.PenaltyApplication {
    public class SetPenaltyApplicationResubmittedRtValidator : AbstractValidator<SetPenaltyApplicationResubmittedRt> {
        public SetPenaltyApplicationResubmittedRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.PENALTY_APP_MAIN_TYPE, OptionListKey.CURRCODE });
            var mainTypeList = optionListMap[OptionListKey.PENALTY_APP_MAIN_TYPE];
            var currCodeList = optionListMap[OptionListKey.CURRCODE];
            RuleFor(r => r).SetValidator(new SetAgentApplicationResubmittedRtValidator(pOptionListService));
            RuleForEach(r => r.Dtl).SetValidator(new SetPenaltyApplicationDtlRtValidator(mainTypeList, currCodeList));
        }
    }
}