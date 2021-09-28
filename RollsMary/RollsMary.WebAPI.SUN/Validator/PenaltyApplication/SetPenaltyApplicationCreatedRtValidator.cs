using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Validator.PenaltyApplication {
    public class SetPenaltyApplicationCreatedRtValidator : AbstractValidator<SetPenaltyApplicationCreatedRt> {
        private readonly List<OptionView> mainTypeList, currCodeList;
        public SetPenaltyApplicationCreatedRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.PENALTY_APP_MAIN_TYPE, OptionListKey.CURRCODE });
            mainTypeList = optionListMap[OptionListKey.PENALTY_APP_MAIN_TYPE];
            currCodeList = optionListMap[OptionListKey.CURRCODE];

            RuleFor(r => r).SetValidator(new SetAgentApplicationCreatedRtValidator(pOptionListService));
            RuleFor(r => r.Dtl).NotEmpty();
            RuleForEach(r => r.Dtl).SetValidator(new SetPenaltyApplicationCreatedDtlRtValidator(mainTypeList, currCodeList));
        }
    }
}