using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public class LookupOptionRepository : OptionListRepository
    {
        private string _types;
        public LookupOptionRepository(string types)
        {
            _types = types;
        }
        public override List<OptionView> GenerateOptions<T>(params T[] param)
        {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc =>
            dc.GetLookUpByTypeByActive(_types, null).Select(opt => new OptionView() { RowID = opt.RowID, Key = opt.wCode, Title = opt.wTitle }).ToList();
            return RetrieveData(logic);
        }
    }
}