using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public class CurrencyOptionRepository : OptionListRepository {
        public override List<OptionView> GenerateOptions<T>(params T[] param) {
            Func<SUN_SUNERPDataContext, List<OptionView>> logic = dc =>
            dc.GetCurrList("", "HKD", "", "").Select(opt => new OptionView() { Key = opt.CurrCode, Title = opt.CName }).ToList();
            return RetrieveData(logic);
        }
    }
}