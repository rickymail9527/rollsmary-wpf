using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication {
    public class SetReturnedCommissionApplicationCreatedRtValidator : AbstractValidator<SetReturnedCommissionApplicationCreatedRt> {
        public SetReturnedCommissionApplicationCreatedRtValidator(IOptionListService pOptionListService) {
            var currCodeList = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            RuleFor(r => r).SetValidator(new SetAgentApplicationCreatedRtValidator(pOptionListService));
            RuleFor(r => r.Dtl).NotEmpty();
            RuleForEach(r => r.Dtl).SetValidator(new SetReturnedCommissionApplicationCreatedDtlRtValidator(currCodeList));
        }
    }
}