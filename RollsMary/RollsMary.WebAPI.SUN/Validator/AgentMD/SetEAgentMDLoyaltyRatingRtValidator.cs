using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetEAgentMDLoyaltyRatingRtValidator : AbstractValidator<SetEAgentMDLoyaltyRatingRt> {
        private IOptionListService _optionListService;

        public SetEAgentMDLoyaltyRatingRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r).Must(CheckLoyalityRatingValid).WithMessage("The loyality rating is not supported.");
        }

        private bool CheckLoyalityRatingValid(SetEAgentMDLoyaltyRatingRt r) {
            if (string.IsNullOrEmpty(r.AgentCodeIn))
                return true;
            else {
                var loyaltyRatingList = _optionListService.GetOptionListBy<string>(OptionListKey.LOYALITYRATING, r.AgentCodeIn);
                return !(loyaltyRatingList == null || loyaltyRatingList.Count() == 0) && loyaltyRatingList.Any(opt => opt.Key.Equals(r.LoyaltyRating));
            }

        }
    }
}