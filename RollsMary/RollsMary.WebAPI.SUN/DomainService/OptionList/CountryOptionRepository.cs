using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public class CountryOptionRepository : OptionListRepository, ICountryOptionRepository {
        public override List<OptionView> GenerateOptions<T>(params T[] param) {
            Func<SUN_SUNERPDataContext, List<OptionView>> logic = dc =>
            dc.GetCountryCode().Select(opt => new OptionView() { RowID = opt.RowID, Key = opt.CountryCode, Title = opt.CName }).ToList();
            return RetrieveData(logic);
        }

        public List<GetCountryCodeResult> RetrieveCountryList() {
            Func<SUN_SUNERPDataContext, List<GetCountryCodeResult>> logic = dc =>
            dc.GetCountryCode().ToList();
            return RetrieveData(logic);
        }
    }
}