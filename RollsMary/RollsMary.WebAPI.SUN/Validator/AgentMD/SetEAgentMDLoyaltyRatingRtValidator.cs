using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class SetEAgentMDLoyaltyRatingRtValidator : AbstractValidator<SetEAgentMDLoyaltyRatingRt>
    {
        private IOptionListService _optionListService;

        public SetEAgentMDLoyaltyRatingRtValidator(IOptionListService pOptionListService)
        {
            _optionListService = pOptionListService;
            RuleFor(r => r.wAgentCodeIn).NotEmpty();
            RuleFor(r => r).Must(CheckLoyalityRatingValid).WithMessage("The loyality rating is not supported.");
        }

        private bool CheckLoyalityRatingValid(SetEAgentMDLoyaltyRatingRt r)
        {
            if (string.IsNullOrEmpty(r.wAgentCodeIn))
                return true;
            else
            {
                var loyaltyRatingList = _optionListService.GetOptionListBy<string>(OptionListKey.LOYALITYRATING, r.wAgentCodeIn);
                return !(loyaltyRatingList == null || loyaltyRatingList.Count() == 0) && loyaltyRatingList.Any(opt => opt.Key.Equals(r.wLoyaltyRating));
            }
                
        }
    }
}