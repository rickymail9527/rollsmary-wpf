using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Validator.AccountApplication {
    public class SetAccountApplicationCreatedRtValidator : AbstractValidator<SetAccountApplicationCreatedRt> {
        public SetAccountApplicationCreatedRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.ACCOUNT_APP_MAIN_TYPE, OptionListKey.ACCOUNT_APP_SUB_TYPE });
            var mainTypeList = optionListMap[OptionListKey.ACCOUNT_APP_MAIN_TYPE];
            var subTypeList = optionListMap[OptionListKey.ACCOUNT_APP_SUB_TYPE];
            RuleFor(r => r).SetValidator(new SetAgentApplicationCreatedRtValidator(pOptionListService));
            RuleFor(r => r.Dtl).NotEmpty();
            RuleForEach(r => r.Dtl).SetValidator(new SetAccountApplicationCreatedDtlRtValidator(mainTypeList, subTypeList));
        }
    }
}