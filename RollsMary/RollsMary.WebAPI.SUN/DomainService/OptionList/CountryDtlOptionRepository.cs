using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public class CountryDtlOptionRepository : OptionListRepository
    {
        private int? _level;
        public int? Level { get{ return _level; } }
        public CountryDtlOptionRepository(int? pLevel)
        {
            _level = pLevel;
        }
        public override List<OptionView> GenerateOptions<T>(params T[] param)
        {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc =>
            dc.GetCountryDtl(_level).Select(opt => new OptionView() { RowID = opt.RowID, Key = opt.wCountryDtlCode, Title = opt.wCName, RefRID = opt.wRefRID, Level = opt.wLevel }).ToList();
            return RetrieveData(logic);
        }
    }
}