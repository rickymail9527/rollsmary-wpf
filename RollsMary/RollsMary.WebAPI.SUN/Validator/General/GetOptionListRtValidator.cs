using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class GetOptionListRtValidator : AbstractValidator<GetOptionListRt>
    {
        public GetOptionListRtValidator()
        {
            RuleFor(r => r.Keys).NotEmpty().Must(CheckKeysValid).WithMessage("Please input valid keys.");
        }

        private bool CheckKeysValid(List<OptionListKey> pKeys)
        {
            return !pKeys.Any(key => key == OptionListKey.UNKNOWN || GetOptionListByAgentCodeInRtValidator.AllowedKeySet.Any(allowdKey => allowdKey == key));
        }
    }
}