using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication {
    public class SetReturnedCommissionApplicationExaminedRtValidator : AbstractValidator<SetReturnedCommissionApplicationExaminedRt> {
        public SetReturnedCommissionApplicationExaminedRtValidator(IOptionListService pOptionListService) {
            var currCodeList = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            RuleFor(r => r).SetValidator(new SetAgentApplicationExaminedRtValidator());
            RuleForEach(r => r.Dtl).SetValidator(new SetReturnedCommissionApplicationDtlRtValidator(currCodeList));
        }
    }
}