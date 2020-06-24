using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication {
    public class GetReturnedCommissionApplicationPreloadDataRtValidator : AbstractValidator<GetReturnedCommissionApplicationPreloadDataRt> {
        private readonly List<OptionView> currCodeList;
        public GetReturnedCommissionApplicationPreloadDataRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}