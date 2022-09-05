using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class TelebetRatioOptLst {

        private static List<Option> __HKDLstPHL = new List<Option>();
        private static List<Option> __CNYLstPHL = new List<Option>();
        private static List<Option> __PHPLstPHL = new List<Option>();
        private static List<Option> __KRWLstPHL = new List<Option>();
        private static List<Option> __USDLstPHL = new List<Option>();

        private static List<Option> __HKDLstVNM = new List<Option>();
        private static List<Option> __CNYLstVNM = new List<Option>();
        private static List<Option> __PHPLstVNM = new List<Option>();
        private static List<Option> __KRWLstVNM = new List<Option>();
        private static List<Option> __USDLstVNM = new List<Option>();


        private static List<Option> __CurrCodeLstForPHL = new List<Option>();
        private static List<Option> __CurrCodeLstForVNM = new List<Option>();
        private static List<Option> __CurrCodeLstForALL = new List<Option>();


        static TelebetRatioOptLst() {



            __CurrCodeLstForPHL.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "HKD").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            __CurrCodeLstForPHL.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "PHP").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            //__CurrCodeLstForPHL.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "KRW").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());


            //Philippine
            __HKDLstPHL.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDLstPHL.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDLstPHL.Add(new Option() { Key = "80.0000", Title = "80%" });

            /*
            __CNYLstPHL.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYLstPHL.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYLstPHL.Add(new Option() { Key = "85.0000", Title = "85%" });
            */

            __PHPLstPHL.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __PHPLstPHL.Add(new Option() { Key = "50.0000", Title = "50%" });



            __KRWLstPHL.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __KRWLstPHL.Add(new Option() { Key = "50.0000", Title = "50%" });
            __KRWLstPHL.Add(new Option() { Key = "75.0000", Title = "75%" });



            __CurrCodeLstForVNM.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "HKD").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            //__CurrCodeLstForVNM.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "USD").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            __CurrCodeLstForVNM.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "UDC").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());

            //Vietnam
            __HKDLstVNM.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDLstVNM.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDLstVNM.Add(new Option() { Key = "80.0000", Title = "80%" });


            __USDLstVNM.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __USDLstVNM.Add(new Option() { Key = "50.0000", Title = "50%" });
            __USDLstVNM.Add(new Option() { Key = "85.0000", Title = "85%" });



            __CurrCodeLstForALL.Add(new Option() { Key = "0.0000", Title = Lang.txtTelbBPlayRatio_0 });
            __CurrCodeLstForALL.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CurrCodeLstForALL.Add(new Option() { Key = "75.0000", Title = "75%" });
            __CurrCodeLstForALL.Add(new Option() { Key = "80.0000", Title = "80%" });
            __CurrCodeLstForALL.Add(new Option() { Key = "85.0000", Title = "85%" });


        }
        public static List<Option> HKDRatioOptionsPHL { get { return __HKDLstPHL; } }
        public static List<Option> PHPRatioOptionsPHL { get { return __PHPLstPHL; } }
        public static List<Option> KRWRatioOptionsPHL { get { return __KRWLstPHL; } }

        public static List<Option> HKDRatioOptionsVNM { get { return __HKDLstVNM; } }
        public static List<Option> USDRatioOptionsVNM { get { return __USDLstVNM; } }

        public static List<Option> CurrCodeOptionsForPHL { get { return __CurrCodeLstForPHL; } }
        public static List<Option> CurrCodeOptionsForVNM { get { return __CurrCodeLstForVNM; } }
        public static List<Option> CurrCodeOptionsForALL { get { return __CurrCodeLstForALL; } }

    }
}
