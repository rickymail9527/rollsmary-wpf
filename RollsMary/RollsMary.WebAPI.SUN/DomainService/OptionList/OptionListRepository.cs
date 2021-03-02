using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public abstract class OptionListRepository : BaseRepository {
        public abstract List<OptionView> GenerateOptions<T>(params T[] param);
        protected T RetrieveData<T>(Func<SUN_SUNERPDataContext, T> logic) {
            return RetrieveDataFromSUNERP(logic);
        }

        protected T RetrieveRollsMaryData<T>(Func<SUNCRMDataContext, T> logic) {
            return RetrieveDataFromRollsMary(logic);
        }
    }
}