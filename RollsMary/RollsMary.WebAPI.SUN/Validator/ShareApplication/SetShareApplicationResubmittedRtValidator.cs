using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.ShareApplication {
    public class SetShareApplicationResubmittedRtValidator : AbstractValidator<SetShareApplicationResubmittedRt> {
        public SetShareApplicationResubmittedRtValidator(IOptionListService pOptionListService) {
            var mainTypeList = pOptionListService.GetOptionListBy<string>(OptionListKey.SHARE_APP_MAIN_TYPE);
            RuleFor(r => r).SetValidator(new SetAgentApplicationResubmittedRtValidator(pOptionListService));
            RuleForEach(r => r.Dtl).SetValidator(new SetShareApplicationDtlRtValidator(mainTypeList));
        }
    }
}