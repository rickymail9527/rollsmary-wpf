using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class BusinessOperationsOptLst {
        private static List<Option> _lst = new List<Option>();

        static BusinessOperationsOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "RI", Title = Lang.txtRetailIndustry });
            _lst.Add(new Option() { Key = "RE", Title = Lang.txtRealEstate });
            _lst.Add(new Option() { Key = "C", Title = Lang.txtCatering });
            _lst.Add(new Option() { Key = "F", Title = Lang.txtFinance });
            _lst.Add(new Option() { Key = "EDU", Title = Lang.txtEducation });
            _lst.Add(new Option() { Key = "TI", Title = Lang.txtTourismIndustry });
            _lst.Add(new Option() { Key = "HI", Title = Lang.txtHotelIndustry });
            _lst.Add(new Option() { Key = "LW", Title = Lang.txtLogisticsWarehouse });
            _lst.Add(new Option() { Key = "CS", Title = Lang.txtConstruction });
            _lst.Add(new Option() { Key = "IT", Title = Lang.txtInformationTechnology });
            _lst.Add(new Option() { Key = "PS", Title = Lang.txtPersonalSocialServices });
            _lst.Add(new Option() { Key = "MF", Title = Lang.txtManufacturing });
            _lst.Add(new Option() { Key = "NR", Title = Lang.txtNaturalResources });
            _lst.Add(new Option() { Key = "MI", Title = Lang.txtMining });
            _lst.Add(new Option() { Key = "TR", Title = Lang.txtTransmission });
            _lst.Add(new Option() { Key = "WS", Title = Lang.txtWholesale });
            _lst.Add(new Option() { Key = "HC", Title = Lang.txtHealthcare });
            _lst.Add(new Option() { Key = "BM", Title = Lang.txtBusinessManagement });



        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}



