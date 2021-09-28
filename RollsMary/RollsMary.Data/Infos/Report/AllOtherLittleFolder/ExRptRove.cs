using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 100.巨額報表Rove
    ///  Export100RptRoveReport
    /// </summary>

    public class ExRptRove : BaseExcelReport, IExcelReport {

        public ExRptRove(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            var _info = new ReportInfo();
            string _agentCodeIn = "";
            long _customerRid = -1;
            bool _isValidComp = true;
            if (__valCollect["pDate"] is string) pDate = Utils.StringToDateTime(__valCollect["pDate"].ToString()) ?? DateTime.UtcNow.AddHours(8);
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) _agentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCustomerRid"] is string) long.TryParse(__valCollect["pCustomerRid"].ToString(), out _customerRid);
            //if (__valCollect["pRowId"] is string) long.TryParse(__valCollect["pRowId"].ToString(), out _rowId);

            List<GetRptRoveResult> _lst = _info.GetRptRove(pDate, pCompNo, _agentCodeIn, _customerRid);
            GetRptRoveResult _record = _lst.Where(q => q.recType == 'H').SingleOrDefault();
            List<GetRptRoveResult> _detail = _lst.Where(q => q.recType == 'D').ToList();

            string _templatePath = string.Empty;
            //RptRoveSamples
            if (pCompNo == 50 || pCompNo == 28 || pCompNo == 80 || pCompNo == 23) {
                //RptRoveSamplesSVP.xlsx
                //50 威尼斯, 28 金沙城,  23 四季, 80 金沙,
                //_templatePath = Server.MapPath("~/ExcelTemplate/RptRoveSamplesSVP.xlsx");
                _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesSVP.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                InitSVPExcel(ref _ws, _record, pCompNo, _agentCodeIn, _customerRid);
            }
            else if (pCompNo == 70 || pCompNo == 22 || pCompNo == 60 || pCompNo == 18) {
                //RptRoveSamplesWynn.xlsx
                //70 永利2, 22 永利鉅星 (+60	永利1 ,18	永利3)
                //_templatePath = Server.MapPath("~/ExcelTemplate/RptRoveSamplesWynn.xlsx");
                _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesWynn.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                InitWynnExcel(ref _ws, _record, pCompNo, _agentCodeIn, _customerRid);
            }
            else if (pCompNo == 16 || pCompNo == 19) {
                //RptRoveSamplesMGM.xlsx
                //16 MGM, 19 MGM33,
                //_templatePath = Server.MapPath("~/ExcelTemplate/RptRoveSamplesMGM.xlsx");
                _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesMGM.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                InitMGMExcel(ref _ws, _record, pCompNo, _agentCodeIn, _customerRid);
            }
            else if (pCompNo == 90 || pCompNo == 27) {
                //RptRoveSamplesCOD.xlsx
                //90 新濠, 27 新濠30
                //_templatePath = Server.MapPath("~/ExcelTemplate/RptRoveSamplesCOD.xlsx");
                _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSamplesCOD.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                InitCODExcel(ref _ws, _record, pCompNo, _agentCodeIn, _customerRid);
            }
            //end RptRoveSamples
            else if (pCompNo == 21 || pCompNo == 24 || pCompNo == 10 || pCompNo == 20 || pCompNo == 17) {
                //21 銀河1,  24 銀河2, 10星際,20 星際(營運)(+ 17 星際3f)
                //RptRoveGalaxy.xlsx
                //_templatePath = Server.MapPath("~/ExcelTemplate/RptRoveGalaxy.xlsx");
                _templatePath = __currDirectory + "ExcelTemplate\\RptRoveGalaxy.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                InitGalaxyExcel(ref _ws, _record, pCompNo, _agentCodeIn, _customerRid);
            }
            else if (pCompNo == 15 || pCompNo == 40 || pCompNo == 26 || pCompNo == 25) {
                //15 蘭桂坊, 40 新葡京, 26 25 凱旋門1 & 21
                //RptRoveSJM.xlsx
                //_templatePath = Server.MapPath("~/ExcelTemplate/RptRoveSJM.xlsx");
                _templatePath = __currDirectory + "ExcelTemplate\\RptRoveSJM.xlsx";
                //__wcf
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                InitRoveSJMExcel(ref _ws, _record, _detail, pCompNo, _agentCodeIn, _customerRid);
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
            return null;
        }

        private void InitRoveSJMExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record, List<GetRptRoveResult> _detail, int _compNo, string _agentCodeIn, long _customerRid)
        {
            //Excel position

            //id 證件
            int _IDRowNum = 31;

            //IDNation 證件發出地
            int _IDNationRowNum = 30;
            int _IDNationRowNum2 = 32;
            int _IDNationOtherRowNum = 31;

            //廳名
            int _roomNameRowNum = 57;

            if (_record != null) {
                //15 蘭桂坊
                //蘭桂坊的ROLLEX巨額報表想SET行業為"博彩",
                //另"協調人聯絡電話"位置：想SET蘭桂坊賬房個電話NO:8891 1133
                string _wOccupation = _record.wCustOccupation;
                string _coordinatorTel = string.Empty;
                if (_compNo == 15) {
                    _wOccupation = "博彩";
                    _coordinatorTel = "8891 1133";
                }

                _ws.Name = _record.wCompCName;

                // CName中文名
                int _nameRowNum = 24;
                _ws.Cells["J" + _nameRowNum].Value = _record.wCustCName;

                int _sexRowNum = 25;
                //Sex
                if (_record.wCustSex == 'M') {
                    _ws.Cells["BQ" + _sexRowNum].Value = true;
                }
                else if (_record.wCustSex == 'F') {
                    _ws.Cells["BR" + _sexRowNum].Value = true;
                }

                //EName 英文名
                int _enameRowNum = 28;
                //--last name 姓
                _ws.Cells["N" + _enameRowNum].Value = GetFamilyName(string.Empty, _record.wCustEName);
                //--first name 名
                _ws.Cells["AF" + _enameRowNum].Value = GetGivenName(string.Empty, _record.wCustEName);

                //證件
                _ws.Cells["S" + _IDRowNum].Value = _record.wCustIDNo;

                //簽證地點
                //--CHN 中國,MAC 澳門  HKG 香港  TWN 臺灣, KOR，韓國
                if (_record.wCustIDIssueCtyCode == "CHN") {
                    _ws.Cells["BQ" + _IDNationRowNum].Value = true;
                }
                else if (_record.wCustIDIssueCtyCode == "MAC") {
                    _ws.Cells["BR" + _IDNationRowNum].Value = true;
                }
                else if (_record.wCustIDIssueCtyCode == "HKG") {
                    _ws.Cells["BS" + _IDNationRowNum].Value = true;
                }
                else if (_record.wCustIDIssueCtyCode == "TWN") {
                    _ws.Cells["BT" + _IDNationRowNum].Value = true;
                }
                //New Row
                else if (_record.wCustIDIssueCtyCode == "KOR") {
                    _ws.Cells["BQ" + _IDNationRowNum2].Value = true;
                }
                else {
                    _ws.Cells["BR" + _IDNationRowNum2].Value = true;
                    _ws.Cells["BI" + _IDNationRowNum2].Value = _record.wCustIDIssuedCty;
                }

                //出生日期
                int _birthDayRowNum = 37;
                //年 m 月 u 日 Z
                if (_record.wCustBirthDate != null) {
                    _ws.Cells["O" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Year;
                    _ws.Cells["W" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Month;
                    _ws.Cells["AB" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Day;
                }

                //地點  index -1
                if (_record.wCustNationalityCode == "CHN") {
                    _ws.Cells["BQ" + (_birthDayRowNum - 1)].Value = true;
                }
                else if (_record.wCustNationalityCode == "MAC") {
                    _ws.Cells["BR" + (_birthDayRowNum - 1)].Value = true;
                }
                else if (_record.wCustNationalityCode == "HKG") {
                    _ws.Cells["BS" + (_birthDayRowNum - 1)].Value = true;
                }
                else if (_record.wCustNationalityCode == "TWN") {
                    _ws.Cells["BT" + (_birthDayRowNum - 1)].Value = true;
                }
                //New Row
                else if (_record.wCustNationalityCode == "KOR") {
                    _ws.Cells["BQ" + (_birthDayRowNum + 3)].Value = true;
                }
                else {
                    _ws.Cells["BR" + (_birthDayRowNum + 3)].Value = true;
                    _ws.Cells["BI" + (_birthDayRowNum + 3)].Value = _record.wCustNationalityCName;
                }

                //地址
                int _addressRowNum = 43;
                int _postRowNum = 47;
                int _postRowNum2 = 50;
                //地址 G
                _ws.Cells["G" + _addressRowNum].Value = _record.wCustAddress;

                //職業默認合作人
                //Checkbox
                _ws.Cells["BR" + _postRowNum].Value = true;
                //_ws.Cells["AA" + _postRowNum2].Value = _record.wCustPost;

                //行業
                _ws.Cells["BG" + _postRowNum].Value = _wOccupation;

                //身份資料之文件
                //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
                //身份證類型
                int _idTypeRowNum = 53;
                if (_record.wCustIDType == "HKID" || _record.wCustIDType == "MOID" || _record.wCustIDType == "CNID") {
                    _ws.Cells["BQ" + _idTypeRowNum].Value = true;
                }
                else if (_record.wCustIDType == "PERMIT") {
                    _ws.Cells["BR" + _idTypeRowNum].Value = true;
                }
                else if (_record.wCustIDType == "PASSPORT") {
                    _ws.Cells["BS" + _idTypeRowNum].Value = true;
                }
                else {
                    _ws.Cells["BT" + _idTypeRowNum].Value = true;
                    _ws.Cells["AR52"].Value = GetIDTypeName(_record.wCustIDType);
                }

                //廳名 M
                _ws.Cells["M" + _roomNameRowNum].Value = _record.wRoomName;

                //中介人編號 15 蘭桂坊, 40 新葡京, 26 25 凱旋門1 & 21
                int _licenseRowNum = 58;
                if (_compNo == 15 || _compNo == 40) {
                    // 蘭桂坊: E153 新葡京: E02
                    _ws.Cells["AF" + _licenseRowNum].Value = (_record.wLicenseNum ?? string.Empty).Replace("E", "");
                }
                else if (_compNo == 25 || _compNo == 26) {
                    //凱旋門: I111
                    _ws.Cells["AK" + _licenseRowNum].Value = (_record.wLicenseNum ?? string.Empty).Replace("I", "");
                }
                else {
                    _ws.Cells["AQ" + _licenseRowNum].Value = _record.wLicenseNum;
                }

                //Agent Name
                _ws.Cells["K61"].Value = _record.wAgentCLastName + _record.wAgentCFirstName;

                //貴賓廳 /圍編號
                _ws.Cells["AW" + _licenseRowNum].Value = (_record.wRoomNum ?? string.Empty).Replace("HJ", "");

                //location 交易娛樂場地點
                int _locationRowNum = 78;
                _ws.Cells["AT" + _locationRowNum].Value = _record.wLocation;

                //簽署日期
                _ws.Cells["J64"].Value = DateTime.Now.Year;
                _ws.Cells["O64"].Value = DateTime.Now.Month;
                _ws.Cells["S64"].Value = DateTime.Now.Day;

                //協調人聯絡電話：
                _ws.Cells["AO64"].Value = _coordinatorTel;

                /* Detail */
                //交易日期
                int _dateRowNum = 78;
                if (_record.wDate != null) {
                    _ws.Cells["P" + _dateRowNum].Value = _record.wDate.Value.ToString("yyyy");
                    _ws.Cells["T" + _dateRowNum].Value = _record.wDate.Value.ToString("MM");
                    _ws.Cells["X" + _dateRowNum].Value = _record.wDate.Value.ToString("dd");
                }

                foreach (GetRptRoveResult _rove in _detail)
                {
                    switch (_rove.wType) {
                        case "B":
                            _ws.Cells["C86"].Value = _rove.wAmount;
                            _ws.Cells["K86"].Value = true;
                            break;

                        case "D1":
                            _ws.Cells["C105"].Value = _rove.wAmount;
                            _ws.Cells["K105"].Value = true;
                            break;

                        case "D2":
                            _ws.Cells["C107"].Value = _rove.wAmount;
                            _ws.Cells["K108"].Value = true;
                            break;

                        case "D3":
                            _ws.Cells["C110"].Value = _rove.wAmount;
                            _ws.Cells["K111"].Value = true;
                            break;

                        case "D4":
                            _ws.Cells["C113"].Value = _rove.wAmount;
                            _ws.Cells["K114"].Value = true;
                            break;

                        case "N":
                            _ws.Cells["C120"].Value = _rove.wAmount;
                            _ws.Cells["K120"].Value = true;
                            break;

                        case "P":
                            _ws.Cells["AH86"].Value = _rove.wAmount;
                            _ws.Cells["AP86"].Value = true;
                            break;

                        case "E1":
                            _ws.Cells["AH91"].Value = _rove.wAmount;
                            _ws.Cells["AP92"].Value = true;
                            break;

                        case "E2":
                            _ws.Cells["AH100"].Value = _rove.wAmount;
                            _ws.Cells["AP101"].Value = true;
                            break;

                        case "K1":
                            _ws.Cells["AH105"].Value = _rove.wAmount;
                            _ws.Cells["AP105"].Value = true;
                            break;

                        case "K2":
                            _ws.Cells["AH107"].Value = _rove.wAmount;
                            _ws.Cells["AP108"].Value = true;
                            break;

                        case "Q1":
                            _ws.Cells["AH113"].Value = _rove.wAmount;
                            _ws.Cells["AP114"].Value = true;
                            break;

                        case "Q2":
                            _ws.Cells["AH116"].Value = _rove.wAmount;
                            _ws.Cells["AP117"].Value = true;
                            break;

                        default:
                            break;
                    }
                }

                //客人輸贏場面紀錄
                int _isEndRowNum = 143;
                _ws.Cells["C" + _isEndRowNum].Value = _record.wEndDateTime == null ? false : true;
            }
        }

        private void InitGalaxyExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record, int _compNo, string _agentCodeIn, long _customerRid)
        {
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
                int _memberNoChkRowNum = 13;
                int _memberNoRowNum = 12;

                //6.location 地點(未完成)  //BQ18,  BR18, BS18
                int _locationRowChkNum = 18;

                //7.Promoter Name  //L21
                int _promoterNameRowNum = 21;
                _ws.Cells["L" + _promoterNameRowNum].Value = _record.wPromoterName;

                //8.Promoter License No  //AX21
                int _licenseNoRowNum = 21;
                _ws.Cells["AX" + _licenseNoRowNum].Value = _record.wLicenseNum;

                //9.合作人姓名
                if (_customerRid > 0) {
                    //選的是會員，則顯示，
                    _ws.Cells["M23"].Value = _record.wCustCName;
                }

                //10.Customer Type  //  BQ26  BR26, BS26,  BT26
                int _customerTypeRowNum = 26;
                // _record.wCustomerType;

                //11.Name  first name K30, 12. lastname: AJ30
                int _nameRowNum = 30;
                _ws.Cells["K" + _nameRowNum].Value = GetFamilyName(null, (_customerRid > 0) ? _record.wCustEName : _record.wCustEName);
                _ws.Cells["AJ" + _nameRowNum].Value = GetGivenName(null, (_customerRid > 0) ? _record.wCustEName : _record.wCustEName);

                //13.Gender  BV31, BW31
                int _genderChkRowNum = 31;
                if (_record.wCustSex == 'M') {
                    _ws.Cells["BV" + _genderChkRowNum].Value = true;
                }
                else if (_record.wCustSex == 'F') {
                    _ws.Cells["BW" + _genderChkRowNum].Value = true;
                }

                //14.Chinese Name  K34
                int _chineseNameRowNum = 34;
                _ws.Cells["K" + _chineseNameRowNum].Value = (_customerRid > 0) ? _record.wCustCName : _record.wCustCName;

                //15.Date Of Birth dd: BB35,MM:BE35,yyyy:BH35
                int _birthDayRowNum = 35;
                if (_record.wCustBirthDate != null) {
                    _ws.Cells["BB" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Day;
                    _ws.Cells["BE" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Month;
                    _ws.Cells["BH" + _birthDayRowNum].Value = _record.wCustBirthDate.Value.Year;
                }

                //16.Place of Birth  A37
                int _birthPlaceRowNum = 37;
                _ws.Cells["A" + _birthPlaceRowNum].Value = _record.wCustBirthPlaceEName + _record.wCustNationalityCName;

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
                int _addressRowNum = 0;

                //City 城市  AK41
                int _cityRowNum = 41;
                //_ws.Cells["AK" + _cityRowNum].Value = _record.wCity;

                //Country 國家  A44
                int _countryRowNum = 44;
                //_ws.Cells["A" + _countryRowNum].Value = _record.wIDNationalityEName + _record.wCustIDIssuedCty;
                _ws.Cells["A" + _countryRowNum].Value = _record.wCustIDIssuedCty;

                //Street 街名  AS43
                int _streetRowNUm = 43;
                _ws.Cells["AS" + _streetRowNUm].Value = _record.wCustAddress;
            }
        }

        private void InitSVPExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record, int _compNo, string _agentCodeIn, long _customerRid)
        {
            bool _isCust = (_customerRid != null && _customerRid > 0) ? true : false;
            if (_record == null) _record = new GetRptRoveResult { };
            if (_record != null) {
                _ws.Name = _record.wCompCName;
                //2. Casino Name 娛樂場 checkbox  BQ6, BR6, BS6
                int _casinoNameRowNum = 6; //
                //50 威尼斯, 28 金沙城, 80 金沙, 23 四季
                if (_compNo == 80) // 80 金沙,
                {
                    _ws.Cells["BQ" + _casinoNameRowNum].Value = true;
                }
                else if (_compNo == 50) //50 威尼斯
                {
                    _ws.Cells["BR" + _casinoNameRowNum].Value = true;
                }
                else if (_compNo == 23 || _compNo == 28) //23 四季,28 金沙城,
                {
                    _ws.Cells["BS" + _casinoNameRowNum].Value = true;
                }

                //Room Name --AX8
                _ws.Cells["AX8"].Value = _record.wRoomName;

                //4.Promoter Name中介人名稱  --M17
                _ws.Cells["M17"].Value = _record.wPromoterName;

                //5.Promoter License No.: --AZ17
                _ws.Cells["AZ17"].Value = _record.wLicenseNum;

                if (_isCust) {
                    //客人

                    //6.Agent Name  --O20
                    _ws.Cells["O20"].Value = _record.wCustCName;

                    //7. Collaborator’s ID No. 代理身份證號碼 --AX20
                    _ws.Cells["AX20"].Value = _record.wCustIDNo;

                    //8.Player's First Name 客人名稱 --L23
                    _ws.Cells["L23"].Value = GetGivenNameFromCName(_record.wCustCName);

                    //9. Player's Last Name 客人姓氏 --AJ23
                    _ws.Cells["AJ23"].Value = GetFamilyNameFromCName(_record.wCustCName);
                }
                else {
                    //戶主

                    //8.Player's First Name 客人名稱 --L23
                    _ws.Cells["L23"].Value = GetGivenNameFromCName(_record.wCustCName);

                    //9. Player's Last Name 客人姓氏 --AJ23
                    _ws.Cells["AJ23"].Value = GetFamilyNameFromCName(_record.wCustCName);
                }

                //10.Gender 性別  checkbox   --BQ23
                int _genderChkRowNum = 23;
                if (_record.wCustSex == 'M') {
                    _ws.Cells["BQ" + _genderChkRowNum].Value = true;
                }
                else if (_record.wCustSex == 'F') {
                    _ws.Cells["BR" + _genderChkRowNum].Value = true;
                }

                //11. Date Of Birth   DD/MM/YYYY --I26
                if (_record.wCustBirthDate != null) {
                    _ws.Cells["I26"].Value = string.Format("{0}/{1}/{2}", _record.wCustBirthDate.Value.Day, _record.wCustBirthDate.Value.Month, _record.wCustBirthDate.Value.Year);
                }

                //12. Place Of Birth checkbox --BQ26, BR26,BS26 ...
                int _birthNationalityRowNum = 26;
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
                    //Other Ename --BF26
                    _ws.Cells["BF26"].Value = _record.wCustBirthPlaceEName;
                    //其他 中文  --BD27
                    _ws.Cells["BD27"].Value = _record.wCustNationalityCName;
                }

                //13.Identification  身份證文件  Checkbox  --BQ29, BR29 ...
                // PERMIT 通行證,MOID 澳門居民身份証 , HKID 香港居民身份証, CNID 中國居民身份証,  PASSPORT 護照  , Other(其它)
                int _idTypeRowNum = 29;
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
                    // Other Ename  --BA29
                    _ws.Cells["BA29"].Value = GetIDTypeEName(_record.wCustIDType);
                    //其它 中文名  --AX30
                    _ws.Cells["AX30"].Value = GetIDTypeName(_record.wCustIDType);
                }

                //14.Identification Issued In: 身份證發出地點  Checkbox --BQ32,BR32,.....
                int _idNationalityRowNum = 32;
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
                    //Other Ename --AN32
                    //_ws.Cells["AN32"].Value = _record.wIDNationalityEName;
                    _ws.Cells["AN32"].Value = string.Empty;
                    //其他 中文  --AL33
                    _ws.Cells["AL33"].Value = _record.wCustIDIssuedCty;
                }

                //15. ID Num. --L35
                _ws.Cells["L35"].Value = _record.wCustIDNo;

                //16.Occupation --AT35
                if (!string.IsNullOrEmpty(_record.wCustPost) && !string.IsNullOrEmpty(_record.wCustOccupation)) {
                    _ws.Cells["AT35"].Value = string.Format("{0} < {1} >", _record.wCustPost, _record.wCustOccupation);
                }
                else {
                    _ws.Cells["AT35"].Value = string.Format("{0} {1} ", _record.wCustPost, _record.wCustOccupation);
                }

                //17.Address --AK38
                _ws.Cells["AK38"].Value = _record.wCustAddress;
            }
        }

        private void InitMGMExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record, int _compNo, string _agentCodeIn, long _customerRid)
        {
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
            if (_record.wCustSex == 'M') {
                _ws.Cells["BR21"].Value = true;
            }
            else if (_record.wCustSex == 'F') {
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
        }

        private void InitCODExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record, int _compNo, string _agentCodeIn, long _customerRid)
        {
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
            if (_record.wCustSex == 'M') {
                _ws.Cells["BR30"].Value = true;
            }
            else if (_record.wCustSex == 'F') {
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
            // MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証, PASSPORT 護照,  PERMIT 通行證,   Other(其它)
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

            //****end Rove Ref No
        }

        private void InitWynnExcel(ref ExcelWorksheet _ws, GetRptRoveResult _record, int _compNo, string _agentCodeIn, long _customerRid)
        {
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
            if (_record.wCustSex == 'M') {
                _ws.Cells["BQ8"].Value = true;
            }
            else if (_record.wCustSex == 'F') {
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
        }
    }
}