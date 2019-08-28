using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public class CurrencyOptionRepository : OptionListRepository
    {
        public override List<OptionView> GenerateOptions<T>(params T[] param)
        {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc =>
            dc.GetCurrList("", "HKD", "", "").Select(opt => new OptionView() { Key = opt.wCurrCode, Title = opt.wCName }).ToList();
            return RetrieveData(logic);
        }
    }
}