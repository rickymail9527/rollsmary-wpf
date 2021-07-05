using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst
{

    public class CheckActionModeLst
    {
        private static List<Option> __lst = new List<Option>();

        static CheckActionModeLst()
        {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtActionCodeChecking_Input });
            __lst.Add(new Option() { Key = "2", Title = Lang.txtActionCodeChecking_Card });
            __lst.Add(new Option() { Key = "3", Title = Lang.txtActionCodeChecking_RoleSettings });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}