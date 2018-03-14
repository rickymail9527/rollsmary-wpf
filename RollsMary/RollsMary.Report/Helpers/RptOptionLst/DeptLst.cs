using RollsMary.Base.Helpers;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers.RptOptionLst
{
    public class DeptLst : OptionLstBase
    {
        public DeptLst()
        {
            if (Options == null)
            {
                Options = new List<Option>();
                foreach (DepartmentModel item in SysInfo.Department)
                {
                    if (string.IsNullOrEmpty(item.wUserLineGrp))
                        Options.Add(new Option() { Key = item.RowID.ToString(), Title = item.wCName });
                }
            }
        }
    }
}
