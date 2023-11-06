using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.OptionList
{
    public interface IOptionListService
    {
        Dictionary<OptionListKey, List<OptionView>> GetOptionListBy<T>(List<OptionListKey> pKeys, params T[] param);
        List<OptionView> GetOptionListBy<T>(OptionListKey pKey, params T[] param);
    }
}