using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;
using System.Globalization;

namespace RollsMary.WebAPI.SUN.Validator.PointApplication {
    public class SetPointApplicationCreatedRtValidator : AbstractValidator<SetPointApplicationCreatedRt> {
        public SetPointApplicationCreatedRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.POINT_APP_MAIN_TYPE, OptionListKey.POINT_APP_SUB_TYPE });
            var mainTypeList = optionListMap[OptionListKey.POINT_APP_MAIN_TYPE];
            var subTypeList = optionListMap[OptionListKey.POINT_APP_SUB_TYPE];
            CultureInfo ci = new CultureInfo("en-US");
            RuleFor(r => r).SetValidator(new SetAgentApplicationCreatedRtValidator(pOptionListService));
            RuleFor(r => r.Dtl).NotEmpty();
            RuleForEach(r => r.Dtl).SetValidator(new SetPointApplicationCreatedDtlRtValidator(mainTypeList, subTypeList, ci));
        }
    }
}