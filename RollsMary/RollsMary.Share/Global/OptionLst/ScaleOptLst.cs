using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class ScaleOptLst {
        private static List<Option> _lst = new List<Option>();

        static ScaleOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "MICRO", Title = Lang.txtMicroEnterprises });
            _lst.Add(new Option() { Key = "SME", Title = Lang.txtSME });
            _lst.Add(new Option() { Key = "LARGE", Title = Lang.txtLargeEnterprise });
            _lst.Add(new Option() { Key = "PUBLIC", Title = Lang.txtPublicSector });
            _lst.Add(new Option() { Key = "FAMILY", Title = Lang.txtFamilyBusiness });
            _lst.Add(new Option() { Key = "GROUP", Title = Lang.txtGroupCompanies });
            _lst.Add(new Option() { Key = "MULTI", Title = Lang.txtMultinationalCompanies });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}




