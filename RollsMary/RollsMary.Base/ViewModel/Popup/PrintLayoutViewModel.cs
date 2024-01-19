using System;
using System.Linq;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using RollsMary.Base.Helpers;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.ViewModel.Popup {
    public class PrintLayoutViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintMessageBase> {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PrintLayoutViewModel>(TypeKey);
        }


        private IBaseRepository _repository;
        public PrintLayoutViewModel(IBaseRepository pRepository) {
            _repository = pRepository;
        }

        protected override void LoadData() {

            if (Msg.wTableName == "Marker" || Msg.wTableName == "SpecialMarker" || Msg.wTableName == "OperateMarkerReceipt") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU.jpg")));
                Width = 680;
                Height = 394;
            } else if (Msg.wTableName == "Marker_Aust") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOUAust.jpg")));
                Width = 775;
                Height = 1200;
            } else if (Msg.wTableName == "Return_Aust") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/AustReceipt.jpg")));
                Width = 568;
                Height = 351;
            } else if (Msg.wTableName == "Marker_korea") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Korea.PNG")));
                Width = 742;
                Height = 485;
            } else if (Msg.wTableName == "Marker_Return") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/chipReceipt.jpg")));
                Width = 680;
                Height = 452;
            } else if (Msg.wTableName == "ChipTran") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/chipDeposit.jpg")));
                Width = 680;
                Height = 442;
            } else if (Msg.wTableName == "ChipTranReceipt") {
                
                if (LoginInfo.wCompLocationGrp == "mac01") {
                    //OP#35446 匯出存卡樣本變更
                    PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/ChipReceipt2.png")));
                    Width = 680;
                    Height = 394;
                } else {
                    PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/chipReceipt.jpg")));
                    Width = 680;
                    Height = 452;
                }
                // OP#42598 列印收據不顯示"顯示結存"
                // BalanceVisibility = Visibility.Visible;
            } else if (Msg.wTableName == "CapitalTran") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/chipDeposit.jpg")));
                Width = 680;
                Height = 442;
            } else if (Msg.wTableName == "CapitalTranReceipt") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/chipReceipt.jpg")));
                Width = 680;
                Height = 452;
                BalanceVisibility = Visibility.Visible;
            } else if (Msg.wTableName == "CapitalTran_Wynn") {
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/chipDepositWynn.jpg")));
                Width = 804;
                Height = 502;
            } else if (Msg.wTableName == "Marker_Cage") {//2018-10-22 OP#21891 星際場館Marker單更改
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Cage.png")));
                Width = 680;
                Height = 394;
            } else if (Msg.wTableName == "Marker_Wynn") {//OP#32559 > OP#35446
                //PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_WynnJoli.png")));
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Cage.png")));
                Width = 680;
                Height = 394;
            } else if (Msg.wTableName == "Marker_OCHO") {//OP#32559
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_OCHO.png")));
                Width = 680;
                Height = 394;
            } else if (Msg.wTableName == "Marker_Return_WynnJoli") {//OP#32632
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Return_WynnJoli.png")));
                Width = 680;
                Height = 394;
            } else if (Msg.wTableName == "Marker_Return_OCHO") {//OP#32632
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Return_OCHO.png")));
                Width = 680;
                Height = 394;
            } else if (Msg.wTableName == "Marker_Return_Wynn") {//OP#32727
                //PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Return_Wynn.jpg")));
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Return_Mac.jpg")));
                Width = 680;
                Height = 394;
            } else if (Msg.wTableName == "Marker_Return_Mac") {//OP#32727
                PrintBackground = new ImageBrush(new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;component/Resources/Images/IOU_Return_Mac.jpg")));
                Width = 680;
                Height = 394;
            }

            // 2023-06-29 OP#470 增加判斷是否為M單
            //2019-07-17 SCM獨立版本時去掉Logo
            if (SysInfo.IsTelB && !Msg.wTableName.Equals("Marker")) {
                PrintBackground = null;
            }

            // OP#1105 綜合理財列印取消二次授權 Contains
            // 用ParentTypeKey 來判斷是否為綜合理財頁面開出的列印
            // RollsMary.Store.ViewModel.RollsMary.Store.ViewModel.FinancialCentreViewModel_1            
            if (this.ParentTypeKey.Split('_')[0].Split('.').Contains("FinancialCentreViewModel")) {
                this.FunctionCd = ViewModelCode.PRINTOUTBASE_FINANCIALCENTRE;
            }        

        }


        private bool __IsShowBalance = false;
        public bool IsShowBalance {
            get {
                return __IsShowBalance;
            }
            set {
                Set(() => IsShowBalance, ref __IsShowBalance, value);
                var field = Fields.Where(x => x.key == "wTxtGrpTotAmt_Cash" || x.key == "wTxtGrpTotAmt").FirstOrDefault();
                if (field != null) {
                    if (value == false) {
                        field.Content = "";
                    } else {
                        field.Content = (BindingEvaluator.GetValue(field.wFieldName, Msg.wSource, field.wConverter, field.wConverterParam, field.wStringFormat) ?? "").ToString();
                    }
                }
            }
        }

        private Visibility __BalanceVisibility = Visibility.Collapsed;
        public Visibility BalanceVisibility {
            get {
                return __BalanceVisibility;
            }
            set {
                Set(() => BalanceVisibility, ref __BalanceVisibility, value);
            }
        }


    }
}
