using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Validator.SpecificCommissionApplication {
    public class SetSpecificCommissionApplicationExaminedRtValidator : AbstractValidator<SetSpecificCommissionApplicationExaminedRt> {
        public SetSpecificCommissionApplicationExaminedRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.SPECIFIC_COMM_MAIN_TYPE, OptionListKey.CURRCODE });
            var mainTypeList = optionListMap[OptionListKey.SPECIFIC_COMM_MAIN_TYPE];
            var currCodeList = optionListMap[OptionListKey.CURRCODE];
            RuleFor(r => r).SetValidator(new SetAgentApplicationExaminedRtValidator());
            RuleForEach(r => r.Dtl).SetValidator(new SetSpecificCommissionApplicationDtlRtValidator(mainTypeList, currCodeList));
        }
    }
}