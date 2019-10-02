using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public class CountryOptionRepository : OptionListRepository, ICountryOptionRepository
    {
        public override List<OptionView> GenerateOptions<T>(params T[] param)
        {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc =>
            dc.GetCountryCode().Select(opt => new OptionView() { RowID = opt.RowID, Key = opt.wCountryCode, Title = opt.wCName }).ToList();
            return RetrieveData(logic);
        }

        public List<GetCountryCodeResult> RetrieveCountryList()
        {
            Func<SUNCRMDataContext, List<GetCountryCodeResult>> logic = dc =>
            dc.GetCountryCode().ToList();
            return RetrieveData(logic);
        }
    }
}