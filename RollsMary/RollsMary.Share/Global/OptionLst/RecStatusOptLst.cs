using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.OptionLst
{
    public class RecStatusOptLst
    {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static RecStatusOptLst()
        {
            __lst.Add(new Option() { Key = "ACTIVE", Title = Lang.typeStatus_ACTIVE });
            __lst.Add(new Option() { Key = "EXPIRED", Title = Lang.typeStatus_EXPIRED });
            __lst.Add(new Option() { Key = "CANCEL", Title = Lang.typeStatus_CANCEL });
            __lstAll.AddRange(__lst);
        }



        public static List<Option> Options
        {
            get
            {
                return __lst;
            }
        }

        public static List<Option> OptionsAll
        {
            get
            {
                return __lstAll;
            }
        }
    }
}
