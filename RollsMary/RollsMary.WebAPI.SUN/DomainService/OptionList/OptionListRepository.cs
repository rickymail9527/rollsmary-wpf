using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Global;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public abstract class OptionListRepository : BaseRepository
    {
        public abstract List<OptionView> GenerateOptions<T>(params T[] param);
        protected T RetrieveData<T>(Func<SUNCRMDataContext, T> logic)
        {
            return RetrieveDataFromRollsMary(logic);
        }
    }
}