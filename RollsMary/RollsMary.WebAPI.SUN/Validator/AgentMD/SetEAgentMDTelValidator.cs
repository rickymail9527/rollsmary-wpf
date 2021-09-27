using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class SetEAgentMDTelValidator : AbstractValidator<SetEAgentMDTel> {
        private List<OptionView> _mdTelRecTypeList;
        public SetEAgentMDTelValidator(IOptionListService pOptionListService) {
            _mdTelRecTypeList = pOptionListService.GetOptionListBy<string>(OptionListKey.MD_TEL_RECTYPE);
            RuleFor(r => r.RefRID).NotEmpty().WithMessage("Please input a valid RefRID.");
            RuleFor(r => r.RecType).NotEmpty().Must(CheckRecTypeValid).WithMessage("The recType is not supported.");
            RuleFor(r => r).SetValidator(new SetEAgentMDTelBaseValidator(pOptionListService));
        }

        private bool CheckRecTypeValid(string pRecType) {
            return string.IsNullOrEmpty(pRecType) || _mdTelRecTypeList.Any(opt => opt.Key.Equals(pRecType));
        }
    }
}