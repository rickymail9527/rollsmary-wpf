using RollsMary.SysRetryProcess.DataContext;
using RollsMary.SysRetryProcess.Helper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SysRetryProcess {
    public class SysRetryProcess {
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
        private Dictionary<string, List<GetSysRetryProcessResult>> __threadRemainData = new Dictionary<string, List<GetSysRetryProcessResult>>();
        //Inclusive，Exclusive用于設置僅啓動RollsMary_to_OP，或OP_to_RollsMary的，或除了类似这些之外的KeyType
        //僅啓動某些Task,e.g.RollsMary_to_OP/OP_to_RollsMary， 從App.config讀取
        private string __inclusiveKeyTypes = string.Empty;
        //開啓除了某些Task之外的Task,從App.config讀取
        private string __exclusiveKeyTypes = string.Empty;
        //當前svc的時間，每次Get Data時取得DateTime.Now
        private DateTime? __currSysRetryProcessDateTime = null;
        //上一次Get Data的時間
        private DateTime? __prevSysRetryProcessDateTime = null;

        private int __totalSysRetryProcessDataCnt = 0;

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

        }

        /// <summary>
        /// 初始Variable
        /// </summary>
        private void InitInStart() {
            __currSysRetryProcessDateTime = null;
            __prevSysRetryProcessDateTime = null;

            __inclusiveKeyTypes = SysRetryProcessUtil.GetAppConfigValue("Inclusive");
            __exclusiveKeyTypes = SysRetryProcessUtil.GetAppConfigValue("Exclusive");

            LogUtil.Log(LogType.Trace, "Inclusive=" + __inclusiveKeyTypes);
            LogUtil.Log(LogType.Trace, "Exclusive=" + __exclusiveKeyTypes);

            //取得maxSubThreads
            int _tempMaxSubThreads = SysRetryProcessUtil.GetAppConfigIntValue("MaxSubThreads") ?? __maxSubThreads;
            LogUtil.Log(LogType.Trace, ("MaxSubThreads=" + _tempMaxSubThreads));
            if (_tempMaxSubThreads >= 3 && _tempMaxSubThreads <= 1000) {
                __maxSubThreads = _tempMaxSubThreads;
            }
        }

        /// <summary>
        /// 每隔10s Get一次Data，然後按wType分類，安排Sub Task處理
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        void _t_Elapsed(object sender, System.Timers.ElapsedEventArgs e) {
            try {
                __elapsedTime++;

                __t.Stop();

                Infos.SysRetryProcessInfo _sysRetryProcessInfo = new Infos.SysRetryProcessInfo();
                List<GetSysRetryProcessResult> _dataList = new List<GetSysRetryProcessResult>();
                //第一次啓動svc時，__currDateTime爲NULL，會Get所有Data，後續會過濾掉前一次的.
                __prevSysRetryProcessDateTime = __currSysRetryProcessDateTime;
                //__currDateTime = DateTime.Now;
                //從db取得數據
                try {
                    if (__inclusiveKeyTypes != "exclude_sysRetryProcess") {
                        _dataList = _sysRetryProcessInfo.GetSysRetryProcess(__inclusiveKeyTypes, __exclusiveKeyTypes, __prevSysRetryProcessDateTime, ref __currSysRetryProcessDateTime);
                        __totalSysRetryProcessDataCnt = _dataList.Count();
                        LogUtil.Log(LogType.Trace, String.Format("****Get SysRetryProcess Count:{0}*****", _dataList.Count));
                        LogUtil.LogListDesc(_dataList, "GetSysRetryProcess");
                        if (_dataList.Count > 0) {
                            //按wKeyType分類
                            var _TypeLst = _dataList.GroupBy(s => s.wType).Select(g => (new { wType = g.Key, wTotal = g.Count() }));
                            foreach (var _typeItem in _TypeLst) {
                                //每個wKeyType安排Sub Task處理
                                LogUtil.Log(LogType.Trace, "Begin Do Work " + _typeItem.wType);
                                DoTaskWork(_dataList.Where(s => s.wType == _typeItem.wType).ToList(), __threadRemainData, _typeItem.wType);
                            }
                        }
                    }

                } catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    string _remark = string.Format("ElapsedTime={0},Inclusive={1},Exclusive={2}", __elapsedTime, __inclusiveKeyTypes, __exclusiveKeyTypes);
                    SysRetryProcessUtil.SendLogToEmail(_ex, _remark);
                }

            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                string _remark = string.Format("ElapsedTime={0},Inclusive={1},Exclusive={2}", __elapsedTime, __inclusiveKeyTypes, __exclusiveKeyTypes);
                SysRetryProcessUtil.SendLogToEmail(_ex, _remark);
            } finally {

                __t.Start();

            }
        }

        /// <summary>
        /// 每個wType安排Sub Task處理
        /// </summary>
        /// <param name="pData"></param>
        /// <param name="pType"></param>
        private void DoTaskWork<T>(List<T> pData, Dictionary<string, List<T>> pThreadRemainData, string pType) {
            /********************************************
                1.默認一個KeyType最大開啓10個sub Task
                2.因爲10s會再Get一次Data, 上一次可能還會有未完成的sub Task, e.g.8個還未完成，即這一次僅需要開啓2個Task    
                3.如果數據數量比較多，僅開啓的2個sub task不全部執行數據，會留一部分數據到下一次，以免這次2個Task的任務過重，下次即將完成的8個 sub Task沒有任務執行。
                **************************************************************/
            try {
                //取得需要開啓Task數量，開10個(默認)
                int _maxThread = GetQueueTypeMaxSubThreads(pType);
                LogUtil.Log(LogType.Trace, string.Format("*** pType={0},maxThread={1}, Data Count={2},RemainData={3}", pType, _maxThread, pData.Count(), pThreadRemainData.Count()));
                //每個sub task分配的Data
                Dictionary<string, List<T>> _eachSubTaskDataLst = new Dictionary<string, List<T>>();
                List<string> _newTaskKey = new List<string>();

                //未完成的Task數量
                int _unCompletedThread = 0;

                //根據目前Task的狀態，判斷需要開多少Task, 以及每個Task需要多少Data, 以及需要保留多少Data，用于下次使用
                for (int i = 0; i < _maxThread; i++) {
                    var key = pType.ToString() + i;
                    if (__threads.ContainsKey(key) && !__threads[key].IsCompleted) {
                        _unCompletedThread++;
                    } else {
                        _newTaskKey.Add(key);
                    }
                    SysRetryProcessUtil.ConsoleLog("key=" + key);
                }

                //合併上一次保留的Data
                if (!pThreadRemainData.ContainsKey(pType)) {
                    pThreadRemainData.Add(pType, new List<T>());
                }
                List<T> _threadDataList = pThreadRemainData[pType];
                int _lastTreadRemainDataCnt = _threadDataList.Count();
                LogUtil.LogListDesc(pData, string.Format("Item ThreadDataList({0})", pType));
                LogUtil.LogListDesc(_threadDataList, string.Format("Last Item TreadRemain({0})", pType));
                //合併
                _threadDataList.AddRange(pData);

                //排序
                if (_threadDataList is List<GetSysRetryProcessResult>) {
                    _threadDataList = _threadDataList.OrderBy(s => ((GetSysRetryProcessResult)(object)s).wCurDateTime).ToList();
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
                        if (_threadDataList is List<GetSysRetryProcessResult>) {
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pTaskKey = _key;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pDataCnt = pData.Count();
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pMaxThread = _maxThread;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pLastThreadRemainDataCnt = _lastTreadRemainDataCnt;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pTotalDataCnt = _totalData;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pNewTaskCount = _newTaskCount;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pEachSubTaskSize = _eachSize;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pTotalSysRetryProcessDataCnt = __totalSysRetryProcessDataCnt;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pCurrSysRetryProcessDateTime = __currSysRetryProcessDateTime;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pPrevSysRetryProcessDateTime = __prevSysRetryProcessDateTime;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pInclusiveKeyTypes = __inclusiveKeyTypes;
                            ((GetSysRetryProcessResult)(object)_threadDataList[0]).pExclusiveKeyTypes = __exclusiveKeyTypes;
                        }
                        _eachSubTaskDataLst[_key].Add(_threadDataList[0]);
                        _threadDataList.RemoveAt(0);
                    }
                }

                //分配后剩下的，保留到下一次的數據
                pThreadRemainData[pType] = _threadDataList;

                LogUtil.LogListDesc(_threadDataList, string.Format("Item ThreadRemainData({0})", pType));

                //demo
                foreach (var item in __threads) {
                    SysRetryProcessUtil.ConsoleLog("__threads, Item=" + item.Key);
                }
                foreach (var item in _eachSubTaskDataLst) {
                    SysRetryProcessUtil.ConsoleLog("_eachSubTaskDataLst, Item=" + item.Key);
                }

                //用剛才分配好的Data, 執行SubTask
                foreach (var _key in _newTaskKey) {
                    if (_eachSubTaskDataLst.ContainsKey(_key)) {
                        LogUtil.Log(LogType.Trace, string.Format("pType={0},fore each={1},Count={2}", pType, _key, _eachSubTaskDataLst[_key].Count()));
                        SysRetryProcessUtil.ConsoleLog(string.Format("pType={0},fore each={1},Count={2}", pType, _key, _eachSubTaskDataLst[_key].Count()));
                    }
                    if (!__threads.ContainsKey(_key)) {
                        if (_eachSubTaskDataLst.ContainsKey(_key)) {
                            __threads.Add(_key, Task.Factory.StartNew(CallSubTaskApi, _eachSubTaskDataLst[_key]));
                            //LogUtil.LogListDesc(_eachSubTaskDataLst[_key], "Sub Task:"+_key);
                        }

                    } else {
                        if (_eachSubTaskDataLst.ContainsKey(_key)) {
                            __threads[_key] = Task.Factory.StartNew(CallSubTaskApi, _eachSubTaskDataLst[_key]);
                            // LogUtil.LogListDesc(_eachSubTaskDataLst[_key], "Sub Task2:" + _key);
                        }
                    }
                }

            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Console.WriteLine(_ex.Message);
                string _remark = string.Format("DoTaskWork,_keyType={0}", pType);
                SysRetryProcessUtil.SendLogToEmail(_ex, _remark);
            }

        }

        /// <summary>
        /// 處理Task Data
        /// </summary>
        private void CallSubTaskApi(object pData) {
            string _type = "";
            try {
                //Loop 處理 Data
                if (pData is List<GetSysRetryProcessResult>) {
                    List<GetSysRetryProcessResult> _dataList = pData as List<GetSysRetryProcessResult>;
                    if (_dataList == null || _dataList.Count() == 0) {
                        return;
                    }
                    _type = _dataList[0].wType ?? "";

                    foreach (var _data in _dataList) {
                        try {
                            LogUtil.Log(LogType.Debug, _data, "D1.CallApi ");
                            __apiProcess.CallApi(_data);
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex, _data, "Error from CallApi");
                            try {
                                Infos.SysRetryProcessInfo _info = new Infos.SysRetryProcessInfo();
                                _data.wResponse = _ex.Message;
                                _info.UpdateSysRetryProcess(_data);
                            } catch {
                            }
                            //if (SysRetryProcessUtil.IsOnTaskItemErrorStop(_data.wType)) {
                            //    throw;
                            //}
                        }
                    }
                } 

                LogUtil.LogListDesc(pData, string.Format("Item Thread CallSubTaskApi({0})", _type));

            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                string _remark = string.Format("CallSubTaskApi,wType={0}", _type);
                SysRetryProcessUtil.SendLogToEmail(_ex, _remark);
            }

        }

        /// <summary>
        /// 取得最大Sub Task
        /// </summary>
        /// <param name="pType"></param>
        /// <returns></returns>
        private int GetQueueTypeMaxSubThreads(string pType) {
            if (SysRetryProcessUtil.IsOnlyOpenOneTask(pType)) {
                return 1;
            }
            return __maxSubThreads;
        }
    }
}
