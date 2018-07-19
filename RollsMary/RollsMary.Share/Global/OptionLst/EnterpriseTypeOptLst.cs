using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class EnterpriseTypeOptLst {
        private static List<Option> _lst = new List<Option>();

        static EnterpriseTypeOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "SOLE", Title = Lang.txtSole });
            _lst.Add(new Option() { Key = "PARTHER", Title = Lang.txtPartnership });
            _lst.Add(new Option() { Key = "UNLIMITED", Title = Lang.txtUnlimitedCompany });
            _lst.Add(new Option() { Key = "LIMITED", Title = Lang.txtLimitedCompany });
            _lst.Add(new Option() { Key = "JOINT", Title = Lang.txtJointliabilityCompany });
            _lst.Add(new Option() { Key = "STOCK", Title = Lang.txtStockLimitedCompany });


        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}




