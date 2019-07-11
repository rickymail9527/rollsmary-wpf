using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.OptionLst {
    public class SpecialDiscountAgentCagegoryOptLst {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static SpecialDiscountAgentCagegoryOptLst() {
            _list.Add(new Option() { Key = "SHAREHOLDER_POINT_TO_CASH_ACC", Title = Lang.txtSpecialDiscountAgentCagegoryTypeSPECIAL_DISCOUNT_POINT_ACC });

        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }
    }

   
}
