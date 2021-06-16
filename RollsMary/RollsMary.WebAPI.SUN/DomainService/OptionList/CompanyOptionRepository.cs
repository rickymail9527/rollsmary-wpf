using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public class CompanyOptionRepository : OptionListRepository {
        public override List<OptionView> GenerateOptions<T>(params T[] param) {
            Func<SUN_SUNERPDataContext, List<OptionView>> logic = dc =>
            dc.GetCompanyList().GroupBy(r => new { r.CompNo, r.CName }).Select(opt => new OptionView() { Key = opt.Key.CompNo.ToString(), Title = opt.Key.CName }).ToList();
            return RetrieveData(logic);
        }
    }
}