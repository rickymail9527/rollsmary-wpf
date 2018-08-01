using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 101.巨額報表Rove
    ///  Export101RptRoveTranReport
    /// </summary>

    public class ExRptRoveTran : BaseExcelReport, IExcelReport {

        public ExRptRoveTran(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            var _info = new ReportInfo();
            string _agentCodeIn = "";
            long _customerRid = -1;
            bool _isValidComp = true;
            //long _rowId = -1;
            //if (__valCollect["pDate"] is string) pDate = Utils.StringToDateTime(__valCollect["pDate"].ToString()) ?? DateTime.UtcNow.AddHours(8);
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) _agentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCustomerRid"] is string) long.TryParse(__valCollect["pCustomerRid"].ToString(), out _customerRid);
            //if (__valCollect["pRowId"] is string) long.TryParse(__valCollect["pRowId"].ToString(), out _rowId);
            try {
                List<GetRptRoveResult> _lst = _info.GetRptRove(pDate, pCompNo, _agentCodeIn, _customerRid);
                //GetRptRoveResult _record = _lst.Where(q => q.recType == "H").SingleOrDefault();
                //List<GetRptRoveResult> _detail = _lst.Where(q => q.recType == "D").ToList();
                //vwRoveTran _roveTran = __wcf.GetVwRoveTranByRowId(_rowId).SingleOrDefault();
                Dictionary<string, List<GetRptRoveResult>> _dict = new Dictionary<string, List<GetRptRoveResult>>();
                if (_lst.Count > 0) {
                    foreach (GetRptRoveResult _rec in _lst) {
                        //if (_dict.ContainsKey(_rec.wAgentCode_Display + "-" + _rec.wCustCName)) {
                        if (_rec.recType.ToString() == "H") {
                            _dict.Add(_rec.wAgentCode_Display + "-" + _rec.wCustCName, new List<GetRptRoveResult>() { _rec });
                        }
                        else {
                            _dict[_rec.wAgentCode_Display + "-" + _rec.wCustCName].Add(_rec);
                        }
                    }
                }

                string _templatePath = string.Empty;
                //RptRoveSamples
                if (pCompNo == 50 || pCompNo == 28 || pCompNo == 80 || pCompNo == 23) {
                    //RptRoveSamplesSVP.xlsx
                    //50 威尼斯, 28 金沙城,  23 四季, 80 金沙,
                    _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesSVP.xlsx"; //Server.MapPath("~/ExcelTemplate/RptRoveSamplesSVP.xlsx");
                    __excel = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    InitRoveTranSVPExcel(ref _ws, _lst.SingleOrDefault());

                }
                else if (pCompNo == 70 || pCompNo == 22 || pCompNo == 60 || pCompNo == 18) {
                    //RptRoveSamplesWynn.xlsx
                    //70 永利2, 22 永利鉅星 (+60	永利1 ,18	永利3)
                    _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesWynn.xlsx"; //Server.MapPath("~/ExcelTemplate/RptRoveSamplesWynn.xlsx");
                    __excel = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    InitRoveTranWynnExcel(ref _ws, _lst.SingleOrDefault());
                }
                else if (pCompNo == 16 || pCompNo == 19) {
                    //RptRoveSamplesMGM.xlsx
                    //16 MGM, 19 MGM33,
                    _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesMGM.xlsx"; //Server.MapPath("~/ExcelTemplate/RptRoveSamplesMGM.xlsx");
                    __excel = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    InitRoveTranMGMExcel(ref _ws, _lst.SingleOrDefault());
                }
                else if (pCompNo == 90 || pCompNo == 27) {
                    //RptRoveSamplesCOD.xlsx
                    //90 新濠, 27 新濠30 
                    _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesCOD.xlsx"; //Server.MapPath("~/ExcelTemplate/RptRoveSamplesCOD.xlsx");
                    __excel = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    InitRoveTranCODExcel(ref _ws, _lst.SingleOrDefault());
                }
                //end RptRoveSamples
                else if (pCompNo == 21 || pCompNo == 24 || pCompNo == 10 || pCompNo == 20 || pCompNo == 17) {
                    //21 銀河1,  24 銀河2, 10星際,20 星際(營運)(+ 17 星際3f) 
                    //RptRoveGalaxy.xlsx
                    _templatePath = __currDirectory + "ExcelTemplate\\RptRoveGalaxy.xlsx"; //Server.MapPath("~/ExcelTemplate/RptRoveGalaxy.xlsx");
                    __excel = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    InitRoveTranGalaxyExcel(ref _ws, _lst.SingleOrDefault());
                }
                else if (pCompNo == 15 || pCompNo == 40 || pCompNo == 26 || pCompNo == 25) {
                    //15 蘭桂坊, 40 新葡京, 26 25 凱旋門1 & 21 
                    //RptRoveSJM.xlsx
                    _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSJM.xlsx"; //Server.MapPath("~/ExcelTemplate/RptRoveSJM.xlsx");
                    //__wcf
                    __excel = ExcelFile.Load(_templatePath);
                    //_excelTpl = ExcelFile.Load(_templatePath);
                    ExcelWorksheet _ws = __excel.Worksheets[0];
                    int _i = 0;
                    int _total = _dict.Count();
                    //foreach (KeyValuePair<string, List<GetRptRoveResult>> _itemLst in _dict) {
                    //    //_ws = __excel.Worksheets.AddCopy(_i.ToString(), _ws);
                    //    _ws.InsertCopy(_i.ToString(), _ws);
                    //    _i++;
                    //}
                    //_i = 1;

                    foreach (KeyValuePair<string, List<GetRptRoveResult>> _itemLst in _dict) {
                        List<GetRptRoveResult> _tempLst = _itemLst.Value;
                        ExcelWorksheet _wsTemp = __excel.Worksheets[_i];
                        InitRoveTranSJMExcel(ref _wsTemp, _tempLst);
                        _i++;
                        //_ws = __excel.Worksheets.AddCopy(_itemLst.Key, _tempWS);
                    }
                    //InitRoveTranSJMExcel(ref _ws, _lst);

                    for (int _j = _total; _j < 49; _j++) {
                        __excel.Worksheets[_total].Delete();
                    }

                }
                else {
                    //PrintTest(string.Format("{0} not exist", pCompNo));
                    _isValidComp = false;
                }
                //  __excel = ExcelFile.LoadFromDirectory(_templatePath, XlsLoadOptions.XlsxDefault);
                //ExcelFile.Load(_templatePath, XlsxOptions.None);
                // __excel = ExcelFile.Load(_templatePath);
                if (_isValidComp) {
                    return ExportExcelStream(__excel);
                }
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }

        private void InitRoveTranSJMExcel(ref ExcelWorksheet _ws, List<GetRptRoveResult> _dataLst) {


            foreach (GetRptRoveResult _data in _dataLst) {

                if (_data.recType.ToString() == "H") {

                    _ws.Name = _data.wDate.GetValueOrDefault().ToString("yyyyMMdd") + _data.wCompCName + _data.wAgentCode_Display + _data.wCustCName;
                    //ExcelWorksheet _wsRtn = __excel.Worksheets.AddCopy(_ws.Name, _ws);

                    //簽署日期
                    _ws.Cells["J64"].Value = DateTime.Now.Year;
                    _ws.Cells["O64"].Value = DateTime.Now.Month;
                    _ws.Cells["S64"].Value = DateTime.Now.Day;

                    //Excel position

                    //廳名
                    int _roomNameRowNum = 57;

                    //15 蘭桂坊  
                    //"協調人聯絡電話"位置：想SET蘭桂坊賬房個電話NO:8891 1133
                    string _coordinatorTel = string.Empty;
                    if (_data.wCompNo == 15) {
                        _coordinatorTel = "8891 1133";
                    }
                    //協調人聯絡電話：
                    _ws.Cells["AO64"].Value = _coordinatorTel;

                    //廳名 M
                    _ws.Cells["M" + _roomNameRowNum].Value = _data.wRoomName;

                    //中介人編號 15 蘭桂坊, 40 新葡京, 26 25 凱旋門1 & 21 
                    int _licenseRowNum = 58;
                    if (_data.wCompNo == 15 || _data.wCompNo == 40) {
                        // 蘭桂坊: E153 新葡京: E02 
                        _ws.Cells["AF" + _licenseRowNum].Value = (_data.wLicenseNum ?? string.Empty).Replace("E", "");
                    }
                    else if (_data.wCompNo == 25 || _data.wCompNo == 26) {
                        //凱旋門: I111
                        _ws.Cells["AK" + _licenseRowNum].Value = (_data.wLicenseNum ?? string.Empty).Replace("I", "");
                    }
                    else {
                        _ws.Cells["AQ" + _licenseRowNum].Value = _data.wLicenseNum;
                    }

                    //Agent Name
                    _ws.Cells["K61"].Value = _data.wAgentCLastName + _data.wAgentCFirstName;

                    //貴賓廳 /圍編號
                    _ws.Cells["AW" + _licenseRowNum].Value = (_data.wRoomNum ?? string.Empty).Replace("HJ", "");

                    //location 交易娛樂場地點
                    int _locationRowNum = 78;
                    _ws.Cells["AT" + _locationRowNum].Value = _data.wLocation;

                    //id 證件
                    int _IDRowNum = 31;

                    //IDNation 證件發出地
                    int _IDNationRowNum = 30;
                    int _IDNationRowNum2 = 32;
                    //int _IDNationOtherRowNum = 31;

                    // CName中文名
                    int _nameRowNum = 24;
                    _ws.Cells["J" + _nameRowNum].Value = _data.wCustCName;

                    int _sexRowNum = 25;
                    //Sex
                    if (_data.wCustSex.ToString() == "M") {
                        _ws.Cells["BQ" + _sexRowNum].Value = true;
                    }
                    else if (_data.wCustSex.ToString() == "F") {
                        _ws.Cells["BR" + _sexRowNum].Value = true;
                    }

                    //EName 英文名
                    int _enameRowNum = 28;
                    //--last name 姓
                    _ws.Cells["N" + _enameRowNum].Value = GetFamilyName(null, _data.wCustEName);
                    //--first name 名
                    _ws.Cells["AF" + _enameRowNum].Value = GetGivenName(null, _data.wCustEName);


                    //證件
                    _ws.Cells["S" + _IDRowNum].Value = _data.wCustIDNo;

                    //簽證地點
                    //--CHN 中國,MAC 澳門  HKG 香港  TWN 臺灣, KOR，韓國 
                    if (_data.wCustIDIssueCtyCode == "CHN") {
                        _ws.Cells["BQ" + _IDNationRowNum].Value = true;
                    }
                    else if (_data.wCustIDIssueCtyCode == "MAC") {
                        _ws.Cells["BR" + _IDNationRowNum].Value = true;
                    }
                    else if (_data.wCustIDIssueCtyCode == "HKG") {
                        _ws.Cells["BS" + _IDNationRowNum].Value = true;
                    }
                    else if (_data.wCustIDIssueCtyCode == "TWN") {
                        _ws.Cells["BT" + _IDNationRowNum].Value = true;
                    }
                    //New Row
                    else if (_data.wCustIDIssueCtyCode == "KOR") {
                        _ws.Cells["BQ" + _IDNationRowNum2].Value = true;
                    }
                    else {
                        _ws.Cells["BR" + _IDNationRowNum2].Value = true;
                        _ws.Cells["BE31"].Value = _data.wCustIDIssuedCty;
                    }

                    //出生日期
                    int _birthDayRowNum = 37;
                    //年 m 月 u 日 Z
                    if (_data.wCustBirthDate != null) {
                        _ws.Cells["O" + _birthDayRowNum].Value = _data.wCustBirthDate.Value.Year;
                        _ws.Cells["W" + _birthDayRowNum].Value = _data.wCustBirthDate.Value.Month;
                        _ws.Cells["AB" + _birthDayRowNum].Value = _data.wCustBirthDate.Value.Day;
                    }

                    //地點  index -1
                    if (_data.wCustNationalityCode == "CHN") {
                        _ws.Cells["BQ" + (_birthDayRowNum - 1)].Value = true;
                    }
                    else if (_data.wCustNationalityCode == "MAC") {
                        _ws.Cells["BR" + (_birthDayRowNum - 1)].Value = true;
                    }
                    else if (_data.wCustNationalityCode == "HKG") {
                        _ws.Cells["BS" + (_birthDayRowNum - 1)].Value = true;
                    }
                    else if (_data.wCustNationalityCode == "TWN") {
                        _ws.Cells["BT" + (_birthDayRowNum - 1)].Value = true;
                    }
                    //New Row
                    else if (_data.wCustNationalityCode == "KOR") {
                        _ws.Cells["BQ" + (_birthDayRowNum + 3)].Value = true;
                    }
                    else {
                        _ws.Cells["BR" + (_birthDayRowNum + 3)].Value = true;
                        _ws.Cells["BE39"].Value = _data.wCustNationalityCName;
                    }

                    //地址
                    int _addressRowNum = 43;
                    int _postRowNum = 47;
                    //int _postRowNum2 = 50;
                    //地址 G
                    _ws.Cells["G" + _addressRowNum].Value = _data.wCustAddress;

                    //職業默認合作人
                    //Checkbox
                    _ws.Cells["BR" + _postRowNum].Value = true;
                    //_ws.Cells["AA" + _postRowNum2].Value = _data.wCustPost;

                    //行業
                    //蘭桂坊的ROLLEX巨額報表想SET行業為"博彩",     
                    //string _wOccupation = _data.wCustOccupation;
                    //string _wOccupation = "博彩";
                    _ws.Cells["BG" + _postRowNum].Value = Lang.txtGambling;

                    //身份資料之文件  
                    //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
                    //身份證類型
                    int _idTypeRowNum = 53;
                    if (_data.wCustIDType == "HKID" || _data.wCustIDType == "MOID" || _data.wCustIDType == "CNID") {
                        _ws.Cells["BQ" + _idTypeRowNum].Value = true;
                    }
                    else if (_data.wCustIDType == "PERMIT") {
                        _ws.Cells["BR" + _idTypeRowNum].Value = true;
                    }
                    else if (_data.wCustIDType == "PASSPORT") {
                        _ws.Cells["BS" + _idTypeRowNum].Value = true;
                    }
                    else {
                        _ws.Cells["BT" + _idTypeRowNum].Value = true;
                        _ws.Cells["AR52"].Value = GetIDTypeName(_data.wCustIDType);
                    }

                    //交易日期
                    int _dateRowNum = 78;
                    _ws.Cells["P" + _dateRowNum].Value = _data.wDate.GetValueOrDefault().Year;
                    _ws.Cells["T" + _dateRowNum].Value = _data.wDate.GetValueOrDefault().Month;
                    _ws.Cells["X" + _dateRowNum].Value = _data.wDate.GetValueOrDefault().Day;


                }
                else { /* Detail */
                    switch (_data.wType) {
                        case "B":
                            _ws.Cells["C86"].Value = _data.wAmount;
                            _ws.Cells["BQ86"].Value = true;
                            _ws.Cells["BS80"].Value = true;
                            _ws.Cells["BQ134"].Value = true;
                            _ws.Cells["BR138"].Value = true;
                            break;
                        case "D1":
                            _ws.Cells["C105"].Value = _data.wAmount;
                            _ws.Cells["BQ105"].Value = true;
                            _ws.Cells["BS80"].Value = true;
                            _ws.Cells["BR138"].Value = true;
                            break;
                        case "D2":
                            _ws.Cells["C107"].Value = _data.wAmount;
                            _ws.Cells["BQ107"].Value = true;
                            _ws.Cells["BS80"].Value = true;
                            _ws.Cells["BR138"].Value = true;
                            break;
                        case "D3":
                            _ws.Cells["C110"].Value = _data.wAmount;
                            _ws.Cells["BQ109"].Value = true;
                            _ws.Cells["BR80"].Value = true;
                            _ws.Cells["BR138"].Value = true;
                            break;
                        case "D4":
                            _ws.Cells["C113"].Value = _data.wAmount;
                            _ws.Cells["BQ111"].Value = true;
                            _ws.Cells["BS80"].Value = true;
                            _ws.Cells["BR138"].Value = true;
                            _ws.Cells["BR136"].Value = true;
                            break;
                        case "N":
                            _ws.Cells["C120"].Value = _data.wAmount;
                            _ws.Cells["BQ113"].Value = true;
                            _ws.Cells["BR138"].Value = true;
                            break;
                        case "P":
                            _ws.Cells["AH86"].Value = _data.wAmount;
                            _ws.Cells["BR86"].Value = true;
                            _ws.Cells["BU80"].Value = true;
                            _ws.Cells["BR134"].Value = true;
                            break;
                        case "E1":
                            _ws.Cells["AH91"].Value = _data.wAmount;
                            _ws.Cells["BR90"].Value = true;
                            _ws.Cells["BR134"].Value = true;
                            break;
                        case "E2":
                            _ws.Cells["AH100"].Value = _data.wAmount;
                            _ws.Cells["BR96"].Value = true;
                            _ws.Cells["BR134"].Value = true;
                            _ws.Cells["BR136"].Value = true;
                            break;
                        case "K1":
                            _ws.Cells["AH105"].Value = _data.wAmount;
                            _ws.Cells["BR105"].Value = true;
                            break;
                        case "K2":
                            _ws.Cells["AH107"].Value = _data.wAmount;
                            _ws.Cells["BR107"].Value = true;
                            break;
                        case "Q1":
                            _ws.Cells["AH113"].Value = _data.wAmount;
                            _ws.Cells["BR111"].Value = true;
                            _ws.Cells["BR80"].Value = true;
                            break;
                        case "Q2":
                            _ws.Cells["AH116"].Value = _data.wAmount;
                            _ws.Cells["BR113"].Value = true;
                            _ws.Cells["BR80"].Value = true;
                            break;
                        default:
                            break;
                    }

                    //客人輸贏場面紀錄
                    if (_data.wEndDateTime != null)
                        _ws.Cells["BQ140"].Value = true;

                } //end if
            } // end foreach
        }

        private void InitRoveTranGalaxyExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record) {
            if (_record != null) {
                DateTime _now = DateTime.Now;
                _ws.Name = _record.wCompCName;

                //2.Transaction Date
                int _tranDataRowNum = 4;
                _ws.Cells["BC" + _tranDataRowNum].Value = _now.Day;//DD
                _ws.Cells["BF" + _tranDataRowNum].Value = _now.Month;//MM
                _ws.Cells["BI" + _tranDataRowNum].Value = _now.Year;//YYYY

                //4.Promoter Room Name 廳名  //AW7
                int _roomNameRowNum = 7;
                _ws.Cells["AW" + _roomNameRowNum].Value = _record.wRoomName;

                //5.Member No  //AD12 , checkbox //BQ13,  BR13
                //int _memberNoChkRowNum = 13;
                //int _memberNoRowNum = 12;

                //6.location 地點(未完成)  //BQ18,  BR18, BS18
                //int _locationRowChkNum = 18;

                //7.Promoter Name  //L21
                int _promoterNameRowNum = 21;
                _ws.Cells["L" + _promoterNameRowNum].Value = _record.wPromoterName;

                //8.Promoter License No  //AX21
                int _licenseNoRowNum = 21;
                _ws.Cells["AX" + _licenseNoRowNum].Value = _record.wLicenseNum;

                //9.合作人姓名
                if (_record.wCustomerRid > 0) {
                    //選的是會員，則顯示，
                    _ws.Cells["M23"].Value = _record.wCustCName;
                }


                //10.Customer Type  //  BQ26  BR26, BS26,  BT26
                //int _customerTypeRowNum = 26;
                // _record.wCustomerType;

                //11.Name  first name K30, 12. lastname: AJ30
                int _nameRowNum = 30;
                _ws.Cells["K" + _nameRowNum].Value = GetFamilyName(null, (_record.wCustomerRid > 0) ? _record.wCustEName : _record.wCustEName);
                _ws.Cells["AJ" + _nameRowNum].Value = GetGivenName(null, (_record.wCustomerRid > 0) ? _record.wCustEName : _record.wCustEName);

                //13.Gender  BV31, BW31
                int _genderChkRowNum = 31;
                if (_record.wCustSex.ToString() == "M") {
                    _ws.Cells["BV" + _genderChkRowNum].Value = true;
                }
                else if (_record.wCustSex.ToString() == "F") {
                    _ws.Cells["BW" + _genderChkRowNum].Value = true;
                }

                //14.Chinese Name  K34
                int _chineseNameRowNum = 34;
                _ws.Cells["K" + _chineseNameRowNum].Value = (_record.wCustomerRid > 0) ? _record.wCustCName : _record.wCustCName;

                //15.Date Of Birth dd: BB35,MM:BE35,yyyy:BH35
                int _birthDayRowNum = 35;
                if (_record.wCustBirthDate != null) {
                    _ws.Cells["BB" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Day;
                    _ws.Cells["BE" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Month;
                    _ws.Cells["BH" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Year;
                }

                //16.Place of Birth  A37
                int _birthPlaceRowNum = 37;
                //_ws.Cells["A" + _birthPlaceRowNum].Value = _record.wBirthNationalityEName + _record.wCustNationalityCName;
                _ws.Cells["A" + _birthPlaceRowNum].Value = _record.wCustNationalityCName;

                //17.Identification 身份證明文件 Y37
                int _idTypeRowNum = 37;
                _ws.Cells["Y" + _idTypeRowNum].Value = GetIDTypeEName(_record.wCustIDType) + GetIDTypeName(_record.wCustIDType);

                //18. ID Issued In.發證地點  AU37
                int _IDNationRowNum = 37;
                //_ws.Cells["AU" + _IDNationRowNum].Value = _record.wIDNationalityEName + _record.wCustIDIssuedCty;
                _ws.Cells["AU" + _IDNationRowNum].Value = _record.wCustIDIssuedCty;

                //19.ID 身份證號  M39
                int _IDRowNum = 39;
                _ws.Cells["M" + _IDRowNum].Value = _record.wCustIDNo;

                //20.Occupation  AX39
                int _occupationRowNum = 39;
                _ws.Cells["AX" + _occupationRowNum].Value = _record.wCustOccupation;

                //21 Address 住址 (只是標題，如下Cite)
                //int _addressRowNum = 0;

                //City 城市  AK41
                //int _cityRowNum = 41;
                //_ws.Cells["AK" + _cityRowNum].Value = _record.wCity;

                //Country 國家  A44
                int _countryRowNum = 44;
                //_ws.Cells["A" + _countryRowNum].Value = _record.wIDNationalityEName + _record.wCustIDIssuedCty;
                _ws.Cells["A" + _countryRowNum].Value = _record.wCustIDIssuedCty;

                //Street 街名  AS43
                int _streetRowNUm = 43;
                _ws.Cells["AS" + _streetRowNUm].Value = _record.wCustAddress;

            }

            if (_record != null) {
                /*
                _ws.Cells["AB100"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wSalesOfNNChips);          //出售泥碼
                _ws.Cells["AB105"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyDeposit);       //櫃檯現金存款
                _ws.Cells["AB107"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRepayment);               //贖回借據或償還貸款
                _ws.Cells["AB113"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherInflow);             //其他流入資金款項的類別(請註明)
                _ws.Cells["M113"].Value = roveTran.wOtherInflowDesc;         //其他流入說明
                //_ws.Cells["Y69"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalInflow);             //總存入金額

                _ws.Cells["BM100"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRedemptionOfNNChips);     //贖回泥碼
                _ws.Cells["BM104"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyWithdrawal);    //櫃檯現金提款
                _ws.Cells["BM108"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wGrantingOfGamingCredit);  //博彩中介人給予客人之博彩貸款/借據
                _ws.Cells["BM110"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTableVerifiedWinnings);   //已確認的贏取博彩彩金
                _ws.Cells["BM118"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherOutflow);            //其他流出資金款項的類別(請註明)
                _ws.Cells["AS118"].Value = roveTran.wOtherOutflowDesc;        //其他流出說明
                */
                //_ws.Cells["BE72"].Value = roveTran.wTotalOutflow;            //總支付金額

                //_ws.Cells["Y54"].Value = roveTran.wVouNo;                   //票單號
                //_ws.Cells["Y54"].Value = roveTran.wRemark;                  //備註
                //_ws.Cells["Y54"].Value = roveTran.wPayeeOnCheque;           //支票收款人
                //_ws.Cells["J67"].Value = roveTran.wTotalInflow - roveTran.wTotalOutflow;           //牽涉金額

                //_ws.Cells["AK67"].Value = _record.wCurDateTime.Value.Month;
                //_ws.Cells["AQ67"].Value = _record.wCurDateTime.Value.Date;
                //_ws.Cells["AW67"].Value = _record.wCurDateTime.Value.Year;
            }
        }

        private void InitRoveTranSVPExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record) {
            bool _isCust = (_record.wCustomerRid != null && _record.wCustomerRid > 0) ? true : false;
            if (_record == null) _record = new GetRptRoveResult { };
            if (_record != null) {
                _ws.Name = _record.wCompCName;
                //2. Casino Name 娛樂場 checkbox  BQ6, BR6, BS6
                int _casinoNameRowNum = 7; //            
                //50 威尼斯, 28 金沙城, 80 金沙, 23 四季
                if (_record.wCompNo == 80) // 80 金沙,
                {
                    _ws.Cells["BQ" + _casinoNameRowNum].Value = true;
                }
                else if (_record.wCompNo == 50) //50 威尼斯
                {
                    _ws.Cells["BR" + _casinoNameRowNum].Value = true;
                }
                else if (_record.wCompNo == 23 || _record.wCompNo == 28) //23 四季,28 金沙城,
                {
                    _ws.Cells["BS" + _casinoNameRowNum].Value = true;
                }

                //Room Name --AX8
                _ws.Cells["AX9"].Value = _record.wRoomName;

                //4.Promoter Name中介人名稱  --M17
                _ws.Cells["M18"].Value = _record.wPromoterName;

                //5.Promoter License No.: --AZ17
                _ws.Cells["AZ18"].Value = _record.wLicenseNum;

                if (_isCust) {
                    //客人 

                    //6.Agent Name  --O20
                    _ws.Cells["O21"].Value = _record.wCustCName;

                    //7. Collaborator’s ID No. 代理身份證號碼 --AX20
                    _ws.Cells["AX21"].Value = _record.wCustIDNo;

                    //8.Player's First Name 客人名稱 --L23
                    _ws.Cells["L24"].Value = GetGivenNameFromCName(_record.wCustCName);

                    //9. Player's Last Name 客人姓氏 --AJ23
                    _ws.Cells["AJ24"].Value = GetFamilyNameFromCName(_record.wCustCName);
                }
                else {
                    //戶主

                    //8.Player's First Name 客人名稱 --L23
                    _ws.Cells["L24"].Value = GetGivenNameFromCName(_record.wCustCName);

                    //9. Player's Last Name 客人姓氏 --AJ23
                    _ws.Cells["AJ24"].Value = GetFamilyNameFromCName(_record.wCustCName);
                }
                //10.Gender 性別  checkbox   --BQ24
                int _genderChkRowNum = 24;
                if (_record.wCustSex.ToString() == "M") {
                    _ws.Cells["BQ" + _genderChkRowNum].Value = true;
                }
                else if (_record.wCustSex.ToString() == "F") {
                    _ws.Cells["BR" + _genderChkRowNum].Value = true;
                }

                //11. Date Of Birth   DD/MM/YYYY --I26
                if (_record.wCustBirthDate != null) {
                    _ws.Cells["I27"].Value = string.Format("{0}/{1}/{2}", _record.wCustBirthDate.Value.Day, _record.wCustBirthDate.Value.Month, _record.wCustBirthDate.Value.Year);
                }

                //12. Place Of Birth checkbox --BQ27, BR27,BS27 ...
                int _birthNationalityRowNum = 27;
                if (_record.wCustNationalityCode == "CHN") {
                    _ws.Cells["BQ" + _birthNationalityRowNum].Value = true;
                }
                else if (_record.wCustNationalityCode == "MAC") {
                    _ws.Cells["BR" + _birthNationalityRowNum].Value = true;
                }
                else if (_record.wCustNationalityCode == "HKG") {
                    _ws.Cells["BS" + _birthNationalityRowNum].Value = true;
                }
                else {
                    _ws.Cells["BT" + _birthNationalityRowNum].Value = true;
                    //Other Ename --BF27 
                    //_ws.Cells["BF27"].Value = _record.wBirthNationalityEName;
                    //其他 中文  --BD28 
                    _ws.Cells["BD28"].Value = _record.wCustNationalityCName;
                }

                //13.Identification  身份證文件  Checkbox  --BQ29, BR29 ...
                // PERMIT 通行證,MOID 澳門居民身份証 , HKID 香港居民身份証, CNID 中國居民身份証,  PASSPORT 護照  , Other(其它)
                int _idTypeRowNum = 30;
                if (_record.wCustIDType == "PERMIT" && _record.wCustIDIssueCtyCode == "CHN") {
                    _ws.Cells["BQ" + _idTypeRowNum].Value = true;
                }
                else if (_record.wCustIDType == "MOID") {
                    _ws.Cells["BR" + _idTypeRowNum].Value = true;
                }
                else if (_record.wCustIDType == "HKID") {
                    _ws.Cells["BS" + _idTypeRowNum].Value = true;
                }
                else if (_record.wCustIDType == "PASSPORT") {
                    _ws.Cells["BT" + _idTypeRowNum].Value = true;
                }
                else {
                    _ws.Cells["BU" + _idTypeRowNum].Value = true;
                    // Other Ename  --BA30
                    _ws.Cells["BA30"].Value = GetIDTypeEName(_record.wCustIDType);
                    //其它 中文名  --AX30
                    _ws.Cells["AX31"].Value = GetIDTypeName(_record.wCustIDType);
                }

                //14.Identification Issued In: 身份證發出地點  Checkbox --BQ32,BR32,.....
                int _idNationalityRowNum = 33;
                if (_record.wCustIDIssueCtyCode == "CHN") {
                    _ws.Cells["BQ" + _idNationalityRowNum].Value = true;
                }
                else if (_record.wCustIDIssueCtyCode == "MAC") {
                    _ws.Cells["BR" + _idNationalityRowNum].Value = true;
                }
                else if (_record.wCustIDIssueCtyCode == "HKG") {
                    _ws.Cells["BS" + _idNationalityRowNum].Value = true;
                }
                else {
                    _ws.Cells["BT" + _idNationalityRowNum].Value = true;
                    //Other Ename --AN33 
                    //_ws.Cells["AN33"].Value = _record.wIDNationalityEName;
                    //其他 中文  --AL34 
                    _ws.Cells["AL34"].Value = _record.wCustIDIssuedCty;
                }

                //15. ID Num. --L36
                _ws.Cells["L36"].Value = _record.wCustIDNo;

                //16.Occupation --AT36
                if (!string.IsNullOrEmpty(_record.wCustPost) && !string.IsNullOrEmpty(_record.wCustOccupation)) {
                    _ws.Cells["AT36"].Value = string.Format("{0} < {1} >", _record.wCustPost, _record.wCustOccupation);
                }
                else {
                    _ws.Cells["AT36"].Value = string.Format("{0} {1} ", _record.wCustPost, _record.wCustOccupation);
                }
                //17.Address --AK39
                _ws.Cells["AK39"].Value = _record.wCustAddress;
            }

            if (_record != null) {
                /*
                _ws.Cells["Y55"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wSalesOfNNChips);          //出售泥碼
                _ws.Cells["Y59"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyDeposit);       //櫃檯現金存款
                _ws.Cells["Y61"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRepayment);               //贖回借據或償還貸款
                _ws.Cells["Y67"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherInflow);             //其他流入資金款項的類別(請註明)
                _ws.Cells["Q68"].Value = roveTran.wOtherInflowDesc;         //其他流入說明
                _ws.Cells["Y70"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalInflow);             //總存入金額

                _ws.Cells["BE53"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRedemptionOfNNChips);     //贖回泥碼
                _ws.Cells["BE57"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyWithdrawal);    //櫃檯現金提款
                _ws.Cells["BE61"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wGrantingOfGamingCredit);  //博彩中介人給予客人之博彩貸款/借據
                _ws.Cells["BE63"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTableVerifiedWinnings);   //已確認的贏取博彩彩金
                _ws.Cells["BE71"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherOutflow);            //其他流出資金款項的類別(請註明)
                _ws.Cells["AW72"].Value = roveTran.wOtherOutflowDesc;        //其他流出說明
                _ws.Cells["BE73"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalOutflow);            //總支付金額
                */
                _ws.Cells["BC5"].Value = _record.wDate.GetValueOrDefault().ToString("dd/MM/yyyy");
                //_ws.Cells["Y54"].Value = roveTran.wVouNo;                   //票單號
                //_ws.Cells["Y54"].Value = roveTran.wRemark;                  //備註
                //_ws.Cells["Y54"].Value = roveTran.wPayeeOnCheque;           //支票收款人
            }
        }

        private void InitRoveTranMGMExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record) {
            if (_record == null) _record = new GetRptRoveResult { };
            ////16 MGM, 19 MGM33,
            //MGM2: VIP Room 29 to 31, MGM33:L33 Villa 5 & 6
            //2.Location --BC7
            _ws.Cells["BC7"].Value = _record.wLocation;

            //3. Customer Type name: e.g.Junket Customer

            //4.Customer Type. Checkbox

            //5.Last Name / 英文，中文  --B13, J13
            _ws.Cells["B13"].Value = GetFamilyName(null, _record.wCustEName);
            _ws.Cells["J13"].Value = GetFamilyNameFromCName(_record.wCustCName);

            //6.First Name 英文，中文  --AN13, AT13
            _ws.Cells["AN13"].Value = GetGivenName(null, _record.wCustEName);
            _ws.Cells["AT13"].Value = GetGivenNameFromCName(_record.wCustCName);

            //8.Address --C15
            _ws.Cells["C15"].Value = _record.wCustAddress;

            //9. Place of Birth --AU15
            _ws.Cells["AU15"].Value = _record.wCustNationalityCName;

            //10.Country  --B17
            _ws.Cells["B17"].Value = _record.wCustIDIssuedCty;

            //11.Day of Birth MM, DD, YYYY --AP16,AS16,AV16
            int _birthDateRowNum = 16;
            if (_record.wCustBirthDate != null) {
                _ws.Cells["AP" + _birthDateRowNum].Value = _record.wCustBirthDate.Value.Month;
                _ws.Cells["AS" + _birthDateRowNum].Value = _record.wCustBirthDate.Value.Day;
                _ws.Cells["AV" + _birthDateRowNum].Value = _record.wCustBirthDate.Value.Year;
            }


            //12 ID Type  chexkbox  --BR18, BS18...
            //Issued By, ID Num,  Nationality
            //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
            int _idTypeRowNum = 18;
            if (_record.wCustIDType == "PASSPORT") {
                _ws.Cells["BR" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "HKID" || _record.wCustIDType == "MOID" || _record.wCustIDType == "CNID") {
                _ws.Cells["BS" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "PERMIT") {
                _ws.Cells["BT" + _idTypeRowNum].Value = true;
            }
            else {
                _ws.Cells["BR" + _idTypeRowNum].Value = true;
                _ws.Cells["AX" + _idTypeRowNum].Value = GetIDTypeName(_record.wCustIDType);
            }
            //Issued By
            _ws.Cells["T19"].Value = _record.wCustIDIssuedCty;
            //ID Num  --AN19
            _ws.Cells["AN19"].Value = _record.wCustIDNo;
            //Nationality
            _ws.Cells["BD19"].Value = _record.wCustNationalityCName;

            //13.Occupation --B22
            _ws.Cells["B22"].Value = _record.wCustOccupation;

            //14.Sex Checkbox --BR21,BR22
            if (_record.wCustSex.ToString() == "M") {
                _ws.Cells["BR21"].Value = true;
            }
            else if (_record.wCustSex.ToString() == "F") {
                _ws.Cells["BR22"].Value = true;
            }


            //15.Customers Account Number --AQ22
            _ws.Cells["AQ22"].Value = _record.wAgentCode_Old;

            //38.Room Name(Casino's Trade Name) --E71
            _ws.Cells["E72"].Value = _record.wRoomName;

            //39.wPromoterName(Casino's Legal Name) --W71
            _ws.Cells["W72"].Value = _record.wPromoterName;

            //40.Promoter's License Number --AT71
            _ws.Cells["AT72"].Value = _record.wLicenseNum;

            //41.Address Where Transaction Occurred --B74
            //Default:Avenida Dr. Sun Yat Sen, NAPE,MGM Macau.
            _ws.Cells["B75"].Value = "Avenida Dr. Sun Yat Sen, NAPE,MGM Macau";

            //42   Country ==  Macau  因为MGM都是要Macau的. --AO74
            _ws.Cells["AO75"].Value = "Macau";

            if (_record != null) {
                /*
                _ws.Cells["R48"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wSalesOfNNChips);          //出售泥碼
                _ws.Cells["R52"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyDeposit);       //櫃檯現金存款
                _ws.Cells["R54"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRepayment);               //贖回借據或償還貸款
                _ws.Cells["R60"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherInflow);             //其他流入資金款項的類別(請註明)
                _ws.Cells["H60"].Value = roveTran.wOtherInflowDesc;         //其他流入說明
                //_ws.Cells["Y69"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalInflow);             //總存入金額

                _ws.Cells["AY48"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRedemptionOfNNChips);     //贖回泥碼
                _ws.Cells["AY52"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyWithdrawal);    //櫃檯現金提款
                _ws.Cells["AY56"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wGrantingOfGamingCredit);  //博彩中介人給予客人之博彩貸款/借據
                _ws.Cells["AY58"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTableVerifiedWinnings);   //已確認的贏取博彩彩金
                _ws.Cells["AY66"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherOutflow);            //其他流出資金款項的類別(請註明)
                _ws.Cells["AL66"].Value = roveTran.wOtherOutflowDesc;        //其他流出說明
                //_ws.Cells["BE72"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalOutflow;            //總支付金額
                */
                //_ws.Cells["Y54"].Value = roveTran.wVouNo;                   //票單號
                //_ws.Cells["Y54"].Value = roveTran.wRemark;                  //備註
                //_ws.Cells["Y54"].Value = roveTran.wPayeeOnCheque;           //支票收款人

                _ws.Cells["I68"].Value = _record.wDate.GetValueOrDefault().Month;
                _ws.Cells["L68"].Value = _record.wDate.GetValueOrDefault().Day;
                _ws.Cells["O68"].Value = _record.wDate.GetValueOrDefault().Year;
            }
        }

        private void InitRoveTranCODExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record) {
            if (_record == null) _record = new GetRptRoveResult { };
            DateTime _dt = DateTime.UtcNow.AddHours(8);
            _ws.Name = _record.wCompCName;
            //****Rove Ref No.
            //Date  14  / 15 ...  --T3
            _ws.Cells["T3"].Value = _dt.Year.ToString().Substring(2, 2);

            //制作日期 --H5, L5,O5
            _ws.Cells["H5"].Value = _dt.Day;
            _ws.Cells["L5"].Value = _dt.Month;
            _ws.Cells["O5"].Value = _dt.Year;

            //Room Name(Casino) --H9
            _ws.Cells["H9"].Value = _record.wRoomName;

            //Location(Hall/Cashier) --J11
            _ws.Cells["J11"].Value = _record.wLocation;

            //1.Reporting entity
            // Entity Name --I17
            _ws.Cells["I17"].Value = _record.wPromoterName;

            //ReporterName --N19 (未實現)
            _ws.Cells["N19"].Value = string.Empty;

            //CompTel --H21
            _ws.Cells["H21"].Value = _record.wCompTel;

            //2.Name --K30
            _ws.Cells["K30"].Value = _record.wCustCName;

            //Sex --BR30  BS30
            if (_record.wCustSex.ToString() == "M") {
                _ws.Cells["BR30"].Value = true;
            }
            else if (_record.wCustSex.ToString() == "F") {
                _ws.Cells["BS30"].Value = true;
            }

            //ID No  --S32
            _ws.Cells["S32"].Value = _record.wCustIDNo;

            //Nationality  --AJ32
            _ws.Cells["AJ32"].Value = _record.wCustIDIssuedCty;

            //Date Of birth   (DD / MM/YYYY ) I34, M34,P34 
            if (_record.wCustBirthDate != null) {
                _ws.Cells["I34"].Value = _record.wCustBirthDate.Value.Day;
                _ws.Cells["M34"].Value = _record.wCustBirthDate.Value.Month;
                _ws.Cells["P34"].Value = _record.wCustBirthDate.Value.Year;
            }

            //Place Of birth AJ34
            _ws.Cells["AJ34"].Value = _record.wCustNationalityCName;

            //Address I35
            _ws.Cells["I35"].Value = _record.wCustAddress;

            // 博彩中介人合作人  checkbox Default set other  --BS47,
            _ws.Cells["BS47"].Value = true;
            //Other 注明  --  BA47
            _ws.Cells["BA47"].Value = _record.wCustOccupation;

            //id type BR52,BR54
            // MOID 澳門居民身份証 ,HKID 香港居民身份証,ID身份證, PASSPORT 護照  ,  VISA 通行證,   Other(其它)
            int _idTypeRowNum = 52;
            int _idTypeRowNum2 = 54;
            if (_record.wCustIDType == "MOID") {
                _ws.Cells["BR" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "HKID") {
                _ws.Cells["BS" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "CNID") {
                _ws.Cells["BT" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "PASSPORT") {
                _ws.Cells["BR" + _idTypeRowNum2].Value = true;
            }
            else if (_record.wCustIDType == "PERMIT") {
                _ws.Cells["BS" + _idTypeRowNum2].Value = true;
            }
            else {
                _ws.Cells["BT" + _idTypeRowNum2].Value = true;
                // Other   --BE54
                _ws.Cells["BE54"].Value = GetIDTypeName(_record.wCustIDType);

            }

            if (_record != null) {
                /*
                _ws.Cells["T81"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wSalesOfNNChips);          //出售泥碼
                _ws.Cells["T84"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyDeposit);       //櫃檯現金存款
                _ws.Cells["T90"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRepayment);               //贖回借據或償還貸款
                //_ws.Cells["R60"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherInflow);             //其他流入資金款項的類別(請註明)
                //_ws.Cells["H60"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherInflowDesc);         //其他流入說明
                //_ws.Cells["Y69"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalInflow);             //總存入金額

                _ws.Cells["BB81"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRedemptionOfNNChips);     //贖回泥碼
                _ws.Cells["BB84"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyWithdrawal);    //櫃檯現金提款
                _ws.Cells["BB90"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wGrantingOfGamingCredit);  //博彩中介人給予客人之博彩貸款/借據
                _ws.Cells["BB94"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTableVerifiedWinnings);   //已確認的贏取博彩彩金
                //_ws.Cells["AY66"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherOutflow;            //其他流出資金款項的類別(請註明)
                //_ws.Cells["AL66"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherOutflowDesc;        //其他流出說明

                //_ws.Cells["BE72"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalOutflow;            //總支付金額
                
                //_ws.Cells["Y54"].Value = roveTran.wVouNo;                   //票單號
                //_ws.Cells["Y54"].Value = roveTran.wRemark;                  //備註
                //_ws.Cells["Y54"].Value = roveTran.wPayeeOnCheque;           //支票收款人
                _ws.Cells["J67"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalInflow - roveTran.wTotalOutflow);           //牽涉金額
                */
                _ws.Cells["AK67"].Value = _record.wDate.GetValueOrDefault().Month;
                _ws.Cells["AQ67"].Value = _record.wDate.GetValueOrDefault().Day;
                _ws.Cells["AW67"].Value = _record.wDate.GetValueOrDefault().Year;
            }
            //****end Rove Ref No
        }

        private void InitRoveTranWynnExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record) {
            if (_record == null) _record = new GetRptRoveResult { };
            _ws.Name = _record.wCompCName;
            //1. Room Name --B4
            _ws.Cells["B4"].Value = _record.wRoomName;

            //License No.  --O4
            _ws.Cells["O4"].Value = _record.wLicenseNum;

            //2. Identification(more item)
            //Name  CName, EName --G6,M6
            _ws.Cells["G6"].Value = _record.wCustCName;
            _ws.Cells["M6"].Value = _record.wCustEName;

            //MemNum  --AB6
            _ws.Cells["AB6"].Value = _record.wAgentCode_Old;

            //Type Id: MOID 澳門居民身份証, HKID 香港居民身份証, CNID 中國居民身份証, PASSPORT 護照,  PERMIT 通行證, Other(其它)--  BQ7 
            int _idTypeRowNum = 7;

            if (_record.wCustIDType == "MOID") {
                _ws.Cells["BQ" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "HKID") {
                _ws.Cells["BR" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "CNID") {
                _ws.Cells["BS" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "PASSPORT") {
                _ws.Cells["BT" + _idTypeRowNum].Value = true;
            }
            else if (_record.wCustIDType == "PERMIT") {
                _ws.Cells["BU" + _idTypeRowNum].Value = true;
            }
            else {
                _ws.Cells["BV" + _idTypeRowNum].Value = true;
                // Other   --AE7
                _ws.Cells["AE7"].Value = GetIDTypeEName(_record.wCustIDType);

            }
            //ID No. --G8
            _ws.Cells["G8"].Value = _record.wCustIDNo;

            //Sex --BQ8,BR8
            if (_record.wCustSex.ToString() == "M") {
                _ws.Cells["BQ8"].Value = true;
            }
            else if (_record.wCustSex.ToString() == "F") {
                _ws.Cells["BR8"].Value = true;
            }

            //Birth Day --B10
            _ws.Cells["B10"].Value = _record.wCustBirthDate;

            //Birth Place  --I10
            _ws.Cells["I10"].Value = _record.wCustNationalityCName;

            //Profession Type default Other
            _ws.Cells["BS15"].Value = true;
            _ws.Cells["AB16"].Value = _record.wCustPost + " " + _record.wCustOccupation;

            //Country --E18
            _ws.Cells["E18"].Value = _record.wCustIDIssuedCty;
            //Address  --M19
            _ws.Cells["M19"].Value = _record.wCustAddress;

            if (_record != null) {
                /*
                _ws.Cells["Q31"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wSalesOfNNChips);          //出售泥碼
                _ws.Cells["Q32"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyDeposit);       //櫃檯現金存款
                _ws.Cells["Q33"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRepayment);               //贖回借據或償還貸款
                _ws.Cells["Q34"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherInflow);             //其他流入資金款項的類別(請註明)
                _ws.Cells["B35"].Value = roveTran.wOtherInflowDesc;         //其他流入說明
                //_ws.Cells["Y69"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalInflow;             //總存入金額

                _ws.Cells["Q38"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wRedemptionOfNNChips);     //贖回泥碼
                _ws.Cells["Q39"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wFrontMoneyWithdrawal);    //櫃檯現金提款
                _ws.Cells["Q41"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wGrantingOfGamingCredit);  //博彩中介人給予客人之博彩貸款/借據
                _ws.Cells["Q42"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTableVerifiedWinnings);   //已確認的贏取博彩彩金
                _ws.Cells["Q43"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wOtherOutflow);            //其他流出資金款項的類別(請註明)
                _ws.Cells["B44"].Value = roveTran.wOtherOutflowDesc;        //其他流出說明

                //_ws.Cells["BE72"].Value = string.Format("{0:#,###.0;-#,###.0}", roveTran.wTotalOutflow;            //總支付金額
                */
                //_ws.Cells["Y54"].Value = roveTran.wVouNo;                   //票單號
                //_ws.Cells["Y54"].Value = roveTran.wRemark;                  //備註
                //_ws.Cells["Y54"].Value = roveTran.wPayeeOnCheque;           //支票收款人
                //_ws.Cells["J67"].Value = roveTran.wTotalInflow - roveTran.wTotalOutflow;           //牽涉金額

                //_ws.Cells["AK67"].Value = _record.wCurDateTime.Value.Month;
                //_ws.Cells["AQ67"].Value = _record.wCurDateTime.Value.Date;
                //_ws.Cells["AW67"].Value = _record.wCurDateTime.Value.Year;
            }
        }
    }
}