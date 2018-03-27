using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class BusinessOperationsOptLst {
        private static List<Option> _lst = new List<Option>();

        static BusinessOperationsOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "EMAIL", Title = Lang.txtRetailIndustry });
            _lst.Add(new Option() { Key = "SMS", Title = Lang.txtRealEstate });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtCatering });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtFinance });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtEducation });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtTourismIndustry });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtHotelIndustry });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtLogisticsWarehouse });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtConstruction });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtInformationTechnology });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtPersonalSocialServices });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtManufacturing });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtNaturalResources });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtMining });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtTransmission });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtWholesale });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtHealthcare });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.txtBusinessManagement });



        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}



