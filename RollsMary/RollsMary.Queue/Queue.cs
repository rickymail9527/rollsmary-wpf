using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Queue {
    public class Queue {
        //讀取Db Timer,所以keyType都通過一個Timer一次過讀取數據，然後按keyType再劃分Sub Task.
        private System.Timers.Timer __t;
        //隔多少秒從db讀取一次Data
        private int __IntervalSecond = 10;
        //最大啓動線程數量
        private int __maxSubThreads = 10;
        ApiProcess __apiProcess;
        //當每一個Task數據超過這值，而且有未完成的sub Task時，將會保留數據到下一個Timer
        private int __eachTaskMoreThanSizeRemainData = 10;
        //Task = wQueueType+SubTaskId
        private Dictionary<string, Task> __threads = new Dictionary<string, Task>();
        //上一次還沒分配完全的數據，會在下一次時再分配
        private Dictionary<string, List<GetApiLogQueueResult>> __threadRemainData = new Dictionary<string, List<GetApiLogQueueResult>>();
        //For eQueProcs
        private Dictionary<string, List<GetQueProcsResult>> __threadDbJobRemainData = new Dictionary<string, List<GetQueProcsResult>>();
        //Inclusive，Exclusive用于設置僅啓動Cali(KeyType=8)，或Smart api(KeyType=9)的，或除了8&9之外的KeyType
        //僅啓動某些Task,e.g.8/9， 從App.config讀取
        private string __inclusiveKeyTypes = string.Empty;
        //開啓除了某些Task之外的Task,從App.config讀取
        private string __exclusiveKeyTypes = string.Empty;
        //是否開啟QueProcs
        private string __isIncludeQueProcs = string.Empty;
        //開啟task去獲取一定時候后需要發CRMTrip的SMS
        private string __isIncludeMDTripSMS = string.Empty;
        //當前svc的時間，每次Get Data時取得DateTime.Now
        private DateTime? __currApiLogDateTime = null;
        //上一次Get Data的時間
        private DateTime? __prevApiLogDateTime = null;

        private DateTime? __currQueProcsDateTime = null;
        private DateTime? __preQueProcsDateTime = null;
        private int __apiLogCallTime = 100000;
        private int __queProcsCallTime = 200000;
        private int __totalApiLogQueueDataCnt = 0;
        //2018-08-22改為從 dbo.mQueProcsGroup 讀取 eQueProcs原本只開一個線程的，但有部份Hold Send sms住左，以下wProcsType將啟動新線程
        //private string __queProcsNewThreadTypes = string.Empty;
        //private string[] __quePpocsNewThreadTypeList = null;

        private bool __isSetMDTripSMSFinish = true;

        //執行次數
        private int __elapsedTime = 0;

        public void StartService() {
            LogUtil.Log(LogType.Trace, "Service Started");
            __apiProcess = new ApiProcess();
            //初始Variable
            InitInStart();
            //開啓Timer Get Data
            __t = new System.Timers.Timer();
            __t.Elapsed += new System.Timers.ElapsedEventHandler(_t_Elapsed);
            __t.Interval = 1000 * __IntervalSecond;
            __t.Start();
        }

        public void StopServer() {
            LogUtil.Log(LogType.Trace, "Service Stopped");
            foreach (var t in __threads.Values) {
                if (t != null) t.Dispose();
            }

            __t.Stop();
        }

        /// <summary>
        /// 初始Variable
        /// </summary>
        private void InitInStart() {
            __currApiLogDateTime = null;
            __prevApiLogDateTime = null;

            __currQueProcsDateTime = null;
            __preQueProcsDateTime = null;

            __inclusiveKeyTypes = QueueUtil.GetAppConfigValue("Inclusive");
            __exclusiveKeyTypes = QueueUtil.GetAppConfigValue("Exclusive");
            __isIncludeQueProcs = QueueUtil.GetAppConfigValue("IsIncludeQueProcs");
            __isIncludeQueProcs = (__isIncludeQueProcs ?? "").Trim();
            __isIncludeMDTripSMS = QueueUtil.GetAppConfigValue("IsIncludeMDTripSMS");
            //2018-08-22改為從 dbo.mQueProcsGroup 讀取 __queProcsNewThreadTypes = QueueUtil.GetAppConfigValue("QueProcsNewThreadTypes");
            LogUtil.Log(LogType.Trace, "Inclusive=" + __inclusiveKeyTypes);
            LogUtil.Log(LogType.Trace, "Exclusive=" + __exclusiveKeyTypes);
            LogUtil.Log(LogType.Trace, "IsIncludeQueProcs=" + __isIncludeQueProcs);
            LogUtil.Log(LogType.Trace, "IsIncludeMDTripSMS=" + __isIncludeMDTripSMS);
            if (__isIncludeQueProcs == "Y") {
                LogUtil.Log(LogType.Trace, (string.Format("***Is Include QueProcs***('{0}')", __isIncludeQueProcs)));
            } else {
                LogUtil.Log(LogType.Trace, string.Format("***Not IncludeQueProcs***('{0}')", __isIncludeQueProcs));
            }
            if (__isIncludeMDTripSMS == "Y") {
                LogUtil.Log(LogType.Trace, string.Format("***Is IncludeCRMSMS***('{0}')", __isIncludeMDTripSMS));
            } else {
                LogUtil.Log(LogType.Trace, string.Format("***Not IncludeCRMSMS***('{0}')", __isIncludeMDTripSMS));
            }
            //取得maxSubThreads
            int _tempMaxSubThreads = QueueUtil.GetAppConfigIntValue("MaxSubThreads") ?? __maxSubThreads;
            LogUtil.Log(LogType.Trace, ("MaxSubThreads=" + _tempMaxSubThreads));
            if (_tempMaxSubThreads >= 3 && _tempMaxSubThreads <= 1000) {
                __maxSubThreads = _tempMaxSubThreads;
            }

            //2018-08-22改為從 dbo.mQueProcsGroup 讀取
            //try {
            //    __quePpocsNewThreadTypeList = __queProcsNewThreadTypes.Split(',').ToArray<string>();
            //} catch (Exception _ex) {
            //    LogUtil.Log(LogType.Error, _ex);
            //}

        }
        /// <summary>
        /// 每隔10s Get一次Data，然後按wQueueType分類，安排Sub Task處理
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        void _t_Elapsed(object sender, System.Timers.ElapsedEventArgs e) {
            try {
                __elapsedTime++;


                __t.Stop();

                Infos.QueueInfo _queueInfo = new Infos.QueueInfo();
                List<GetApiLogQueueResult> _dataList = new List<GetApiLogQueueResult>();
                //第一次啓動svc時，__currDateTime爲NULL，會Get所有Data，後續會過濾掉前一次的.
                __prevApiLogDateTime = __currApiLogDateTime;
                __preQueProcsDateTime = __currQueProcsDateTime;
                //__currDateTime = DateTime.Now;
                //從db取得數據
                try {
                    if (__inclusiveKeyTypes != "exclude_apilog") {
                        _dataList = _queueInfo.GetApiLogQueue(__inclusiveKeyTypes, __exclusiveKeyTypes, __prevApiLogDateTime, ref __currApiLogDateTime);
                        __totalApiLogQueueDataCnt = _dataList.Count();
                        LogUtil.Log(LogType.Trace, String.Format("****Get ApiLog Count:{0}*****,prevApiLogDateTime:{1},currApiLogDateTime:{2}", _dataList.Count, String.Format("{0:yyyy-MM-dd HH:mm:ss.ffffff}", __prevApiLogDateTime), String.Format("{0:yyyy-MM-dd HH:mm:ss.ffffff}", __currApiLogDateTime)));
                        //LogUtil.WriteWindow_EventLog(String.Format("****Get ApiLog Count:{0}, inclusiveKeyTypes:{1}*****", _dataList.Count, __inclusiveKeyTypes));
                        if (_dataList.Count > 0) {
                            __apiLogCallTime++;
                            int _showOrder = 1;
                            DateTime _dtGetDataTime = DateTime.Now;
                            _dataList.ForEach(d => {
                                d.pCallTime = __apiLogCallTime;
                                d.pRecordCount = __totalApiLogQueueDataCnt;
                                d.pShowOrder = _showOrder++;
                                d.pStepAGetDataDateTime = _dtGetDataTime;
                            });
                            LogUtil.LogListDesc(_dataList, "GetApiLogQueue");

                            //按wKeyType分類
                            var _queueTypeLst = _dataList.GroupBy(s => s.wQueueType).Select(g => (new { wQueueType = g.Key, wTotal = g.Count() })).ToList();
                            foreach (var _queueTypeItem in _queueTypeLst) {
                                //每個wKeyType安排Sub Task處理
                                LogUtil.Log(LogType.Trace, "Begin Do Work " + _queueTypeItem.wQueueType);
                                DoTaskWork(_dataList.Where(s => s.wQueueType == _queueTypeItem.wQueueType).ToList(), __threadRemainData, _queueTypeItem.wQueueType);
                            }

                            try {
                                //有部份wQueueType沒Get到時
                                List<string> _remainDataList = __threadRemainData.Where(s => s.Value != null && s.Value.Count() > 0).Select(s => s.Key).ToList();
                                foreach (var _remainKey in _remainDataList) {
                                    if (_queueTypeLst.Where(s => s.wQueueType.Contains(_remainKey)).Count() == 0) {
                                        DoTaskWork(new List<GetApiLogQueueResult>(), __threadRemainData, _remainKey);
                                    }

                                }
                            } catch (Exception _ex) {
                                LogUtil.Log(LogType.Error, _ex);
                            }

                        } else {
                            try {
                                //沒有Get到Data時
                                if (__threadRemainData != null && __threadRemainData.Count() > 0) {
                                    foreach (var _remainKey in __threadRemainData.Where(s => s.Value != null && s.Value.Count() > 0).Select(s => s.Key)) {
                                        DoTaskWork(new List<GetApiLogQueueResult>(), __threadRemainData, _remainKey);
                                    }
                                }
                            } catch (Exception _ex) {
                                LogUtil.Log(LogType.Error, _ex);
                            }

                        }
                    }

                } catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    string _remark = string.Format("ElapsedTime={0},Inclusive={1},Exclusive={2}", __elapsedTime, __inclusiveKeyTypes, __exclusiveKeyTypes);
                    QueueUtil.SendLogToEmail(_ex, _remark);
                }

                if (__isIncludeQueProcs == "Y") {
                    //DB job for eQueProcs
                    var _procList = _queueInfo.GetQueProcs(__preQueProcsDateTime, ref __currQueProcsDateTime);
                    LogUtil.Log(LogType.Trace, String.Format("QP1.0 QueProcs GetQueProcs Count:{0}，preQueProcsDateTime:{1}, currQueProcsDateTime:{2}", _procList.Count, String.Format("{0:yyyy-MM-dd HH:mm:ss.ffffff}", __preQueProcsDateTime), String.Format("{0:yyyy-MM-dd HH:mm:ss.ffffff}", __currQueProcsDateTime)));

                    string _allOtherQueueType = string.Format("{0}_{1}", QueueType.DBJob, "ALL");
                    if (_procList.Count > 0) {
                        __queProcsCallTime++;
                        DateTime _dtGetDataTime = DateTime.Now;
                        int _recordCount = _procList.Count;
                        int _showOrder = 1;
                        _procList.ForEach(p => {
                            p.pCallTime = __queProcsCallTime;
                            p.pRecordCount = _recordCount;
                            p.pShowOrder = _showOrder++;
                            p.pStepAGetDataDateTime = _dtGetDataTime;
                        });
                        LogUtil.LogListDesc(_procList, "QP.2 Get GetQueProcs");
                        //QueProcs eQueProcs原本只開一個線程的，但有部份Hold Send sms住左，以下wProcsType將啟動新線程，
                        //除了在__quePpocsNewThreadTypeList新開wProcsType，別的部份只開一個Task
                        //2018.8.16 (#R51018 QUEUE PROCESS 分GROUP 開THREAD) 將__quePpocsNewThreadTypeList修改成了_quePpocsNewGroupCodeLst新開wGroupCode
                        var _quePpocsNewGroupCodeLst = _procList.GroupBy(p => p.wGroupCode).Select(o => (new { wGroupCode = o.Key })).ToList();
                        foreach (var _newTaskGroupCode in _quePpocsNewGroupCodeLst) {
                            if (_newTaskGroupCode.wGroupCode != null) {
                                List<GetQueProcsResult> _newQueProcsList = _procList.Where(p => p.wGroupCode == _newTaskGroupCode.wGroupCode).ToList();
                                if (_newQueProcsList != null && _newQueProcsList.Count() > 0) {
                                    string _newGroupCode = string.Format("{0}_{1}", QueueType.DBJob, _newTaskGroupCode.wGroupCode);
                                    LogUtil.Log(LogType.Trace, String.Format("QP1.1  QueProcs DoTaskWork {0}, {1}Records", _newGroupCode, _newQueProcsList.Count()));
                                    DoTaskWork(_newQueProcsList, __threadDbJobRemainData, _newGroupCode);
                                }
                            }
                        }
                        //別的部份 
                        List<GetQueProcsResult> _allOtherQueProcsList = _procList.Where(p => p.wGroupCode == null).ToList();
                        LogUtil.Log(LogType.Trace, String.Format("QP.1.2 QueProcs DoTaskWork {0}, {1}Records", _allOtherQueueType, _allOtherQueProcsList.Count()));
                        DoTaskWork(_allOtherQueProcsList, __threadDbJobRemainData, _allOtherQueueType);
                        /*
                        //按Db Job分類
                        var _procsTypeLst = _procList.GroupBy(s => s.wProcsType).Select(g => (new { wProcsType = g.Key, wTotal = g.Count() }));
                        foreach (var _queueTypeItem in _procsTypeLst) {
                            string _queueType = string.Format("{0}_{1}", QueueType.DBJob, _queueTypeItem.wProcsType);
                            LogUtil.Log(LogType.Trace, string.Format("QueProcs DoTaskWork {0}", _queueType));
                            DoTaskWork(_procList.Where(s => s.wProcsType == _queueTypeItem.wProcsType).OrderByDescending(s=>s.wPriority).ToList(), __threadDbJobRemainData, _queueType);
                        }
                        */
                    } else {
                        //沒有Get到Data時的處理
                        try {
                            if (__threadDbJobRemainData != null && __threadDbJobRemainData.Where(s => s.Value != null && s.Value.Count() > 0).Count() > 0) {
                                List<string> _dbJobKeyList = __threadDbJobRemainData.Where(s => s.Value != null && s.Value.Count() > 0).Select(s => s.Key).ToList();
                                foreach (var _remainKey in _dbJobKeyList) {
                                    int _remainCnt = (__threadDbJobRemainData.ContainsKey(_remainKey) && __threadDbJobRemainData[_remainKey] != null) ? __threadDbJobRemainData[_remainKey].Count() : 0;
                                    LogUtil.Log(LogType.Trace, String.Format("QP.1.3 QueProcs DoTaskWork Remain {0}, {1}Records", _remainKey, _remainCnt));
                                    DoTaskWork(new List<GetQueProcsResult>(), __threadDbJobRemainData, _remainKey);
                                }

                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                        }

                    }
                }

                if (__isIncludeMDTripSMS == "Y") {
                    try {
                        if (__isSetMDTripSMSFinish) {
                            Task.Run(() => CallSetMDTripSMS());
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                    }

                }

            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                string _remark = string.Format("ElapsedTime={0},Inclusive={1},Exclusive={2}", __elapsedTime, __inclusiveKeyTypes, __exclusiveKeyTypes);
                QueueUtil.SendLogToEmail(_ex, _remark);
            } finally {

                __t.Start();

            }
        }

        /// <summary>
        /// 每個wQueueType安排Sub Task處理
        /// </summary>
        /// <param name="pData"></param>
        /// <param name="pQueueType"></param>
        private void DoTaskWork<T>(List<T> pData, Dictionary<string, List<T>> pThreadRemainData, string pQueueType) {
            /********************************************
                1.默認一個KeyType最大開啓10個sub Task(除了CALI_API,SMARTAPI僅一個sub task)
                2.因爲10s會再Get一次Data, 上一次可能還會有未完成的sub Task, e.g.8個還未完成，即這一次僅需要開啓2個Task    
                3.如果數據數量比較多，僅開啓的2個sub task不全部執行數據，會留一部分數據到下一次，以免這次2個Task的任務過重，下次即將完成的8個 sub Task沒有任務執行。
                **************************************************************/
            try {
                //取得需要開啓Task數量，pQueueType=CALI_API,SMARTAPI  Only開一個，其他開10個(默認)
                int _maxThread = GetQueueTypeMaxSubThreads(pQueueType);
                int _remainCnt = (pThreadRemainData.ContainsKey(pQueueType) && pThreadRemainData[pQueueType] != null) ? pThreadRemainData[pQueueType].Count() : 0;
                LogUtil.Log(LogType.Trace, string.Format("***Q2.1 pQueueType={0},maxThread={1}, Data Count={2},QueueType Remain={3},Total RemainData={4}", pQueueType, _maxThread, pData.Count(), _remainCnt, pThreadRemainData.Count()));
                //每個sub task分配的Data
                Dictionary<string, List<T>> _eachSubTaskDataLst = new Dictionary<string, List<T>>();
                List<string> _newTaskKey = new List<string>();

                //未完成的Task數量
                int _unCompletedThread = 0;

                //根據目前Task的狀態，判斷需要開多少Task, 以及每個Task需要多少Data, 以及需要保留多少Data，用于下次使用
                for (int i = 0; i < _maxThread; i++) {
                    var key = pQueueType.ToString() + i;
                    if (__threads.ContainsKey(key) && !__threads[key].IsCompleted) {
                        _unCompletedThread++;
                    } else {
                        _newTaskKey.Add(key);
                    }
                    QueueUtil.ConsoleLog("key=" + key);
                }

                //全部未完成Log下
                if (_maxThread == _unCompletedThread) {
                    LogUtil.Log(LogType.Trace, string.Format("Q2.2.1***All Thread uncomplete，waiting  for ...., pQueueType={0},maxThread={1},UnCompletedThread={2}, Data Count={3},QueueType Remain={4}", pQueueType, _maxThread, _unCompletedThread, pData.Count(), _remainCnt));
                } else if (_unCompletedThread > 0) {
                    LogUtil.Log(LogType.Trace, string.Format("Q2.2.2 ***Part Thread uncomplete，waiting ..., pQueueType={0},maxThread={1},UnCompletedThread={2}, Data Count={3},QueueType Remain={4}", pQueueType, _maxThread, _unCompletedThread, pData.Count(), _remainCnt));
                } else {
                    LogUtil.Log(LogType.Trace, string.Format("Q2.2.3***Doing  pQueueType={0},maxThread={1},UnCompletedThread={2}, Data Count={3},QueueType Remain={4}", pQueueType, _maxThread, _unCompletedThread, pData.Count(), _remainCnt));
                }

                //合併上一次保留的Data
                if (!pThreadRemainData.ContainsKey(pQueueType)) {
                    pThreadRemainData.Add(pQueueType, new List<T>());
                }
                List<T> _threadDataList = pThreadRemainData[pQueueType];
                int _lastTreadRemainDataCnt = _threadDataList.Count();
                LogUtil.LogListDesc(pData, string.Format("Q2.3 For Merge data Item ThreadDataList({0})", pQueueType));
                LogUtil.LogListDesc(_threadDataList, string.Format("Q2.3.1 For Merge data Last Item TreadRemain({0})", pQueueType));
                //合併
                if (pData != null) {
                    _threadDataList.AddRange(pData);
                }


                //排序
                if (_threadDataList is List<GetApiLogQueueResult>) {
                    _threadDataList = _threadDataList.OrderBy(s => ((GetApiLogQueueResult)(object)s).OrderPriority).ThenBy(s => ((GetApiLogQueueResult)(object)s).wCurDateTime).ToList();
                } else if (_threadDataList is List<GetQueProcsResult>) {
                    _threadDataList = _threadDataList.OrderBy(s => ((GetQueProcsResult)(object)s).wPriority).ThenBy(s => ((GetQueProcsResult)(object)s).wCrtDt).ToList();
                }

                //需要增加Task的數量
                int _newTaskCount = _maxThread - _unCompletedThread;
                //數據總數
                int _totalData = _threadDataList.Count();
                //每個SubTask的數量
                int _eachSize = (int)Math.Ceiling(_totalData * 1.0 / _newTaskCount) + 1;
                if (_eachSize > __eachTaskMoreThanSizeRemainData) {
                    if (_maxThread == 1) {
                        _eachSize = _totalData;
                    } else {
                        _eachSize = (int)Math.Ceiling(_totalData * 1.0 / _maxThread) + 1;
                    }
                }


                //分配Data給Sub task,
                //按優先級，for each分配給每個sub task，以使每個sub task首先處理的都是按優先順序的
                for (int i = 0; i < _eachSize; i++) {
                    if (_threadDataList.Count() == 0) {
                        break;
                    }
                    //每個sub task
                    foreach (var _key in _newTaskKey) {
                        if (_threadDataList.Count() == 0) {
                            break;
                        }

                        if (!_eachSubTaskDataLst.ContainsKey(_key)) {
                            _eachSubTaskDataLst[_key] = new List<T>();
                        }
                        //分配后，Remove
                        if (_threadDataList is List<GetApiLogQueueResult>) {
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pStepBAssignTaskDateTime = DateTime.Now;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pTaskKey = _key;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pDataCnt = pData.Count();
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pMaxThread = _maxThread;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pLastThreadRemainDataCnt = _lastTreadRemainDataCnt;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pTotalDataCnt = _totalData;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pNewTaskCount = _newTaskCount;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pEachSubTaskSize = _eachSize;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pTotalApiLogDataCnt = __totalApiLogQueueDataCnt;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pCurrApiLogDateTime = __currApiLogDateTime;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pPrevApiLogDateTime = __prevApiLogDateTime;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pInclusiveKeyTypes = __inclusiveKeyTypes;
                            ((GetApiLogQueueResult)(object)_threadDataList[0]).pExclusiveKeyTypes = __exclusiveKeyTypes;
                        } else if (_threadDataList is List<GetQueProcsResult>) {
                            ((GetQueProcsResult)(object)_threadDataList[0]).pStepBAssignTaskDateTime = DateTime.Now;
                        }
                        _eachSubTaskDataLst[_key].Add(_threadDataList[0]);
                        _threadDataList.RemoveAt(0);
                    }
                }

                //分配后剩下的，保留到下一次的數據
                pThreadRemainData[pQueueType] = _threadDataList;

                LogUtil.LogListDesc(_threadDataList, string.Format("Q2.5 After Assign, Item ThreadRemainData({0})", pQueueType));

                //demo
                foreach (var item in __threads) {
                    QueueUtil.ConsoleLog("__threads, Item=" + item.Key);
                }
                foreach (var item in _eachSubTaskDataLst) {
                    QueueUtil.ConsoleLog("_eachSubTaskDataLst, Item=" + item.Key);
                }

                //用剛才分配好的Data, 執行SubTask
                foreach (var _key in _newTaskKey) {
                    if (_eachSubTaskDataLst.ContainsKey(_key)) {
                        LogUtil.Log(LogType.Trace, string.Format("Q2.6 ContainsKey pQueueType={0},fore each={1},Count={2}", pQueueType, _key, _eachSubTaskDataLst[_key].Count()));
                        QueueUtil.ConsoleLog(string.Format("pQueueType={0},fore each={1},Count={2}", pQueueType, _key, _eachSubTaskDataLst[_key].Count()));
                    } else {
                        LogUtil.Log(LogType.Trace, string.Format("Q2.6.2 Not ContainsKey  pQueueType={0},fore each={1},Count={2}", pQueueType, _key, 0));
                    }
                    if (!__threads.ContainsKey(_key)) {
                        if (_eachSubTaskDataLst.ContainsKey(_key)) {
                            LogUtil.LogListDesc(_eachSubTaskDataLst[_key], string.Format("Q2.7.1 Task.Factory.StartNew({0})", _key));
                            __threads.Add(_key, Task.Factory.StartNew(CallSubTaskApi, _eachSubTaskDataLst[_key]));
                            //LogUtil.LogListDesc(_eachSubTaskDataLst[_key], "Sub Task:"+_key);
                        }

                    } else {
                        if (_eachSubTaskDataLst.ContainsKey(_key)) {
                            LogUtil.LogListDesc(_eachSubTaskDataLst[_key], string.Format("Q2.7.2 Task.Factory.StartNew({0})", _key));
                            __threads[_key] = Task.Factory.StartNew(CallSubTaskApi, _eachSubTaskDataLst[_key]);
                            // LogUtil.LogListDesc(_eachSubTaskDataLst[_key], "Sub Task2:" + _key);
                        }
                    }
                }

            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Console.WriteLine(_ex.Message);
                string _remark = string.Format("DoTaskWork,_keyType={0}", pQueueType);
                QueueUtil.SendLogToEmail(_ex, _remark);
            }

        }

        /// <summary>
        /// 處理Task Data
        /// </summary>
        private void CallSubTaskApi(object pData) {
            string _queueType = "";
            int _logTotalCnt = 0;
            int _logCurrentCnt = 0;
            try {
                //Loop 處理 Data
                if (pData is List<GetApiLogQueueResult>) {
                    List<GetApiLogQueueResult> _dataList = pData as List<GetApiLogQueueResult>;
                    if (_dataList == null || _dataList.Count() == 0) {
                        return;
                    }
                    _queueType = _dataList[0].wQueueType ?? "";
                    _logTotalCnt = _dataList.Count();
                    _logCurrentCnt = 0;

                    foreach (var _data in _dataList) {
                        try {
                            _logCurrentCnt++;
                            _data.pStepCStartDoingDateTime = DateTime.Now;
                            LogUtil.Log(LogType.Debug, _data, string.Format("D1.CallApi  {0}/{1}", _logCurrentCnt, _logTotalCnt));
                            __apiProcess.CallApi(_data);
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex, _data, "Error from CallApi");
                            _data.pStepDDoneDateTime = DateTime.Now;
                            try {
                                Infos.QueueInfo _info = new Infos.QueueInfo();
                                _data.wResponse = _ex.Message;
                                _info.UpdateApiLog(_data);
                            } catch {
                            }
                            if (QueueUtil.IsOnTaskItemErrorStop(_data.wQueueType)) {
                                throw;
                            }
                        } finally {
                            _data.pStepDDoneDateTime = DateTime.Now;
                            LogDataDone(_data);
                        }
                    }
                } else if (pData is List<GetQueProcsResult>) {
                    List<GetQueProcsResult> _dataList = pData as List<GetQueProcsResult>;
                    if (_dataList == null || _dataList.Count() == 0) {
                        return;
                    }
                    _queueType = QueueType.DBJob;
                    _logTotalCnt = _dataList.Count();
                    _logCurrentCnt = 0;
                    foreach (var _data in _dataList) {
                        try {
                            _logCurrentCnt++;
                            _data.pStepCStartDoingDateTime = DateTime.Now;
                            LogUtil.Log(LogType.Debug, _data, string.Format("CallExeProcs {0}/{1}", _logCurrentCnt, _logTotalCnt));
                            __apiProcess.CallExeProcs(_data);
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex, _data, "Error from CallExeProcs");
                            string _remark = string.Format("CallSubTaskApi->QueProcs,wQueueType={0}", _queueType);
                            QueueUtil.SendLogToEmail(_ex, _remark);
                        } finally {
                            _data.pStepDDoneDateTime = DateTime.Now;
                            LogDataDone(_data);
                        }
                    }
                }

                LogUtil.LogListDesc(pData, string.Format("Q3.1.1 CallSubTaskApi({0}) Item Thread Done!", _queueType));
                /************************************
                  wQueueType=CALI_API/SMARTAPI，有一個有Error，則不處理下一個step(停止Loop)，這個考慮一下後續要如何處理
                **************************************/

            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                string _remark = string.Format("CallSubTaskApi,wQueueType={0}", _queueType);
                QueueUtil.SendLogToEmail(_ex, _remark);
            }

        }

        private void CallSetMDTripSMS() {
            try {
                __isSetMDTripSMSFinish = false;
                __apiProcess.ProcessSetMDTripSMS();

            } finally {
                if (__isSetMDTripSMSFinish == false) {
                    __isSetMDTripSMSFinish = true;
                }
            }
        }

        /// <summary>
        /// 記錄運行時間過長的Data 
        /// </summary>
        private void LogDataDone(GetQueProcsResult pData) {
            try {
                int _runTimeMoreThanMinuteLog = 20;
                TimeSpan _ts = (DateTime)(pData.pStepDDoneDateTime ?? DateTime.Now) - (DateTime)(pData.pStepCStartDoingDateTime ?? DateTime.Now);
                if (_ts.TotalMinutes > _runTimeMoreThanMinuteLog) {
                    //超過20分鐘Log Warn
                    LogUtil.Log(LogType.Warn, pData, string.Format("Q2.3.1 CallExeProcs(Running for too long, More than {0} Minutes)", (int)_ts.TotalMinutes));
                }

                LogUtil.Log(LogType.Debug, pData, string.Format("Q2.3.2 CallExeProcs(Runing {0} Second)", (int)_ts.TotalSeconds));
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
        }

        /// <summary>
        /// 記錄運行時間過長的Data 
        /// </summary>
        private void LogDataDone(GetApiLogQueueResult pData) {
            try {
                int _runTimeMoreThanMinuteLog = 20;
                TimeSpan _ts = (DateTime)(pData.pStepDDoneDateTime ?? DateTime.Now) - (DateTime)(pData.pStepCStartDoingDateTime ?? DateTime.Now);
                if (_ts.TotalMinutes > _runTimeMoreThanMinuteLog) {
                    //超過20分鐘Warn Log
                    LogUtil.Log(LogType.Warn, pData, string.Format("Q2.3.2 CallApi(Running for too long, More than {0} Minutes)", (int)_ts.TotalMinutes));
                }
                LogUtil.Log(LogType.Debug, pData, string.Format("Q2.3.2 CallApi(Runing {0} Second)", (int)_ts.TotalSeconds));

            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
        }
        /// <summary>
        /// 取得最大Sub Task,  CALI_API,SMARTAPI 默認Only開一個Task
        /// </summary>
        /// <param name="pQueueType"></param>
        /// <returns></returns>
        private int GetQueueTypeMaxSubThreads(string pQueueType) {
            if (QueueUtil.IsOnlyOpenOneTask(pQueueType)) {
                return 1;
            } else if (pQueueType == QueueType.Sms_UO) {
                return __maxSubThreads / 2;
            }
            return __maxSubThreads;
        }

        #region WriteLog
        private void WriteEventLog(string pMsg) {
            WriteEventLog(LogSourceType.Error, pMsg);
        }
        private void WriteEventLog(LogSourceType pType, string pMsg) {
            try {
                QueueUtil.WriteLog(pMsg);
                pMsg = pMsg ?? string.Empty;
                /*
                if (pMsg.Length > 30000) {
                    pMsg = pMsg.Substring(0, 30000);
                }
                string sSource;
                string sLog;
                string _type = pType.ToString();
                if (_type.Length > 10) {
                    _type = _type.Substring(0, 10);
                }
                sSource = "RollsMary.Svc." + _type;
                sLog = "RollsMaryLog";

                if (!EventLog.SourceExists(sSource))
                    EventLog.CreateEventSource(sSource, sLog);

                EventLog.WriteEntry(sSource, pMsg);
                */
            } catch (Exception ex) {
                QueueUtil.WriteLog(ex.Message);
            }
        }
        #endregion



    }
}
