using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {

    public class MDAgentJobCategory {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();



        static MDAgentJobCategory() {

            __lst.Add(new Option() { Key = "Option1", Title = Lang.txtPeripheralBetting });
            __lst.Add(new Option() { Key = "Option2", Title = Lang.txtOnlineGambling });
            __lst.Add(new Option() { Key = "Option3", Title = Lang.txtEntityCasino });
            __lst.Add(new Option() { Key = "Option4", Title = Lang.txtInternetFraud });
            __lst.Add(new Option() { Key = "Option5", Title = Lang.txtRetailIndustry });
            __lst.Add(new Option() { Key = "Option6", Title = Lang.txtRealEstate });
            __lst.Add(new Option() { Key = "Option7", Title = Lang.txtCatering });
            __lst.Add(new Option() { Key = "Option8", Title = Lang.txtFinanceIndustry });
            __lst.Add(new Option() { Key = "Option9", Title = Lang.txtEducationIndustry });
            __lst.Add(new Option() { Key = "Option10", Title = Lang.txtTourism });
            __lst.Add(new Option() { Key = "Option11", Title = Lang.txtHotelIndustry });
            __lst.Add(new Option() { Key = "Option12", Title = Lang.txtLogisticsIndustry });
            __lst.Add(new Option() { Key = "Option13", Title = Lang.txtConstructionIndustry });
            __lst.Add(new Option() { Key = "Option14", Title = Lang.txtTechnologyResearch });
            __lst.Add(new Option() { Key = "Option15", Title = Lang.txtServicesIndustry });
            __lst.Add(new Option() { Key = "Option16", Title = Lang.txtManufacturingIndustry });
            __lst.Add(new Option() { Key = "Option17", Title = Lang.txt_NaturalResources_Food_Agriculture });
            __lst.Add(new Option() { Key = "Option18", Title = Lang.txt_Mining_Quarrying_Power_FuelProduction });
            __lst.Add(new Option() { Key = "Option19", Title = Lang.txt_Design_Publishing_Art_VideoCommunication });
            __lst.Add(new Option() { Key = "Option20", Title = Lang.txtTradeIndustry });
            __lst.Add(new Option() { Key = "Option21", Title = Lang.txtMedicalInsurance });
            __lst.Add(new Option() { Key = "Option22", Title = Lang.txtBusinessManagement });
            __lst.Add(new Option() { Key = "Option23", Title = Lang.txt_PublicAdministration_GovernmentAffairs });
            __lst.Add(new Option() { Key = "Option24", Title = Lang.txt_Arts_Entertainment });

            __lstAll.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            __lstAll.AddRange(__lst);


        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionAll { get { return __lstAll; } }

    }
}
