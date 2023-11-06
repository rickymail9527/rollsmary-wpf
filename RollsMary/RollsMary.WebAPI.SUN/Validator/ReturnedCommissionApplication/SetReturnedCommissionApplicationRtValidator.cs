using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication {
    public class SetReturnedCommissionApplicationRtValidator : AbstractValidator<SetReturnedCommissionApplicationRt> {
        public SetReturnedCommissionApplicationRtValidator(IOptionListService pOptionListService) {
            var currCodeList = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            RuleFor(r => r).SetValidator(new SetAgentApplicationRtValidator(pOptionListService));
            RuleForEach(r => r.Dtl).SetValidator(new SetReturnedCommissionApplicationDtlRtValidator(currCodeList));
        }
    }
}