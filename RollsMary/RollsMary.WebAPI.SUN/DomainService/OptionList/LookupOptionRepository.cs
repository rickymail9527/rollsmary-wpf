using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public class LookupOptionRepository : OptionListRepository {
        public LookupOptionRepository() {
        }
        public override List<OptionView> GenerateOptions<T>(params T[] param) {
            Func<SUN_SUNERPDataContext, List<OptionView>> logic = dc =>
            dc.GetLookUpItemListByTypes(param[0] as string).Select(opt => new OptionView() { RowID = opt.RowID, Key = opt.RecCode, Title = opt.Title, RecType = opt.RecType, Desc = opt.RecDesc }).ToList();
            return RetrieveData(logic);
        }
        public List<OptionView> GenerateRMOptions<T>(params T[] param) {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc =>
            dc.GetLookUpByTypeByActive(param[0] as string, null).Select(opt => new OptionView() { RowID = opt.RowID, Key = opt.wCode, Title = opt.wTitle, RecType = opt.wType, Desc = opt.wDescr }).ToList();
            return RetrieveRollsMaryData(logic);
        }
    }
}