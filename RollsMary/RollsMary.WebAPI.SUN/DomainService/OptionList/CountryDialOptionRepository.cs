using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public class CountryDialOptionRepository : OptionListRepository
    {
        public override List<OptionView> GenerateOptions<T>(params T[] param)
        {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc =>
            dc.GetCountryCode().Select(opt => new OptionView() {RowID = opt.RowID, Key = opt.wCountryCode.ToString(), Title = $"{opt.wCName} (+ {opt.wDialCode})" }).ToList();
            return RetrieveData(logic);
        }
    }
}