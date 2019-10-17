using System;
using System.Collections.Generic;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public interface ICountryOptionRepository
    {
        List<GetCountryCodeResult> RetrieveCountryList();
    }
}