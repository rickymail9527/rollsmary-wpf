using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication {
    public class SetReturnedCommissionApplicationResubmittedRtValidator : AbstractValidator<SetReturnedCommissionApplicationResubmittedRt> {
        public SetReturnedCommissionApplicationResubmittedRtValidator(IOptionListService pOptionListService) {
            var currCodeList = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            RuleFor(r => r).SetValidator(new SetAgentApplicationResubmittedRtValidator(pOptionListService));
            RuleForEach(r => r.Dtl).SetValidator(new SetReturnedCommissionApplicationDtlRtValidator(currCodeList));
        }
    }
}