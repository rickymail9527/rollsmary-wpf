using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Runtime.InteropServices;

namespace RollsMary.Master.ViewModel {

    public class CompanyDtlCompanyCoverageViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        [ComVisibleAttribute(true)]
        public class CallFromWebBroswer {

            private decimal lng;
            private decimal lat;
            private decimal radius;

            public void UpdateCompanyCoverage(decimal plng, decimal plat, decimal pradius) {
                //System.Windows.MessageBox.Show(input);
                lng = plng;
                lat = plat;
                radius = pradius;
            }
            public decimal GetLng() {
                return lng;
            }
            public decimal GetLat() {
                return lat;
            }
            public decimal GetRadius() {
                return radius;
            }
        }

        public CallFromWebBroswer objCallFromWebBroswer = new CallFromWebBroswer();

        System.Windows.Threading.DispatcherTimer dispatcherTimer = new System.Windows.Threading.DispatcherTimer();
        public CompanyDtlCompanyCoverageViewModel() {
            IsBusy = true;
        }

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompanyDtlCompanyCoverageViewModel>(TypeKey);
        }


        private string __WebAddress;
        public string WebAddress {
            get { return __WebAddress; }
            set {
                Set(() => WebAddress, ref __WebAddress, value);
            }
        }

        private string __HtmlDoc;
        public string HtmlDoc {
            get { return __HtmlDoc; }
            set {
                Set(() => HtmlDoc, ref __HtmlDoc, value);
            }
        }



        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPANYDTL;
            SetDtlTitleName(Lang.txtCompanyDtl);
            //@@ ModuleTitle = this.TitleName;

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public void WebBrowserLoadCompleted() {
            IsBusy = false;
        }


        private async void LoadData() {
            IsBusy = true;
            MasterRepository _repository = new MasterRepository();
            GetCompanyRt _rt = new GetCompanyRt() { pLocation = "", bPageNum = 1, bPageSize = 999, pCName = "" };
            GetCompanyRp _u = await _repository.GetCompany(_rt);
            string sEndPoint = SysInfo.STR_ENDPOINT;
            if (sEndPoint.EndsWith(@"Services/")) {
                sEndPoint = sEndPoint.Substring(0, sEndPoint.Length - 9);
            }
            GetCompanyCoverageResult pIn = (GetCompanyCoverageResult)(ParamIn.bData);

            if (pIn.wRadius != 0)
                WebAddress = sEndPoint + @"HTMLPage/SetCompanyCoverageMap.html?" + "lng=" + pIn.wLongitude.ToString() + "&lat=" + pIn.wLatitude.ToString() + "&radius=" + pIn.wRadius.ToString();
            else
                WebAddress = sEndPoint + @"HTMLPage/SetCompanyCoverageMap.html";
        }

        public override void Run_SaveCommand() {

            GetCompanyCoverageResult pOut = (GetCompanyCoverageResult)(ParamIn.bData);

            pOut.wLongitude = decimal.Parse(objCallFromWebBroswer.GetLng().ToString());
            pOut.wLatitude = decimal.Parse(objCallFromWebBroswer.GetLat().ToString());
            pOut.wRadius = decimal.Parse(objCallFromWebBroswer.GetRadius().ToString());

            ParamOut = new ModelBase() {
                bData = pOut,
                bActionType = ParamIn.bActionType

            };
            Run_CloseCommand(PopupResultType.Success);
        }



    }
}