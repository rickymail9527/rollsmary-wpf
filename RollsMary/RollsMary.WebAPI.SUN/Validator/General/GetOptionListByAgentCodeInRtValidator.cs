using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class GetOptionListByAgentCodeInRtValidator : AbstractValidator<GetOptionListByAgentCodeInRt>
    {
        public static readonly HashSet<OptionListKey> AllowedKeySet = new HashSet<OptionListKey>()
        {
            OptionListKey.LOYALITYRATING
        };
        public GetOptionListByAgentCodeInRtValidator()
        {
            RuleFor(r => r.Keys).NotEmpty().Must(CheckKeysValid).WithMessage("Please input valid keys.");
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }

        private bool CheckKeysValid(List<OptionListKey> pKeys)
        {
            return !pKeys.Any(key => key == OptionListKey.UNKNOWN || !AllowedKeySet.Any(allowdKey => allowdKey == key));
        }
    }
}