using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public class CountryDialOptionRepository : OptionListRepository {
        public override List<OptionView> GenerateOptions<T>(params T[] param) {
            Func<SUN_SUNERPDataContext, List<OptionView>> logic = dc =>
            dc.GetCountryCode().Select(opt => new OptionView() { RowID = opt.RowID, Key = opt.CountryCode.ToString(), Title = $"{opt.CName} (+ {opt.DialCode})" }).ToList();
            return RetrieveData(logic);
        }
    }
}