using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class GetEAgentMDTelRtValidator : AbstractValidator<GetEAgentMDTelListRt> {
        private List<OptionView> _mdTelRecTypeList;
        public GetEAgentMDTelRtValidator(IOptionListService pOptionListService) {
            _mdTelRecTypeList = pOptionListService.GetOptionListBy<string>(OptionListKey.MD_TEL_RECTYPE);
            RuleFor(r => r.RefRID).GreaterThan(0).WithMessage("Please input a valid refRID.");
            RuleFor(r => r.UserID).GreaterThan(0).WithMessage("Please input a valid userID.");
            RuleFor(r => r.RecType).Must(CheckRecTypeValid).WithMessage("The recType is not supported.");
        }

        private bool CheckRecTypeValid(string pRecType) {
            return string.IsNullOrEmpty(pRecType) || _mdTelRecTypeList.Any(opt => opt.Key.Equals(pRecType));
        }
    }
}