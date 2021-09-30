using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList {
    public interface ICountryOptionRepository {
        List<GetCountryCodeResult> RetrieveCountryList();
    }
}