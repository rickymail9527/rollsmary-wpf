using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public class AddressListOptionRepository : OptionListRepository
    {
        private int? _level;
        public int? Level { get { return _level; } }
        public AddressListOptionRepository(int? pLevel)
        {
            _level = pLevel;
        }
        public override List<OptionView> GenerateOptions<T>(params T[] param)
        {
            Func<SUNCRMDataContext, List<OptionView>> logic = dc =>
            dc.GetAddressList(_level, string.Empty, string.Empty).Select(opt => new OptionView() { RowID = opt.RowID.Value, Key = opt.wCountryCode, Title = opt.wCName, RefRID = opt.wRefID, Level = opt.wLevel.Value }).ToList();
            return RetrieveData(logic);
        }
    }
}