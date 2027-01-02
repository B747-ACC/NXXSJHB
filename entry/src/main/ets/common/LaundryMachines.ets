import { http } from '@kit.NetworkKit';

/**
 * 懒人洗/胖乖洗衣门店（南京晓庄学院方山校区）。
 * 这里展示的是门店接口公开的空闲机位数据，不包含逐台使用中机器。
 */
export const LAUNDRY_STORE_ID: string = '202008151143140000013977411588';
export const LAUNDRY_STORE_NAME: string = '洗135-晓庄学院';

export interface LaundryMachineType {
  machineTypeId: string;
  machineTypeName: string;
  idleCount: number;
  workingCount: number;
}

export interface LaundryMachine {
  id: string;
  name: string;
  status: number;
}

export interface LaundryMachineGroup {
  area: string;
  machines: LaundryMachine[];
}

interface MachineTypesData {
  items?: LaundryMachineType[];
}

interface MachineTypesApiResponse {
  code: number;
  data?: MachineTypesData;
}

interface MachineListData {
  items?: LaundryMachine[];
  goodsPage?: number;
}

interface MachineListApiResponse {
  code: number;
  data?: MachineListData;
}

async function postForm(path: string, body: string): Promise<string> {
  const request = http.createHttp();
  try {
    const response = await request.request('https://userapi.qiekj.com/' + path, {
      method: http.RequestMethod.POST,
      header: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'phoneBrand': 'OTHER'
      },
      extraData: body,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: 10000,
      readTimeout: 12000
    });
    if (response.responseCode !== 200) {
      throw new Error('HTTP ' + response.responseCode);
    }
    return response.result as string;
  } finally {
    request.destroy();
  }
}

export async function fetchLaundryMachineTypes(): Promise<LaundryMachineType[]> {
  const text = await postForm('machineModel/nearByList',
    'shopId=' + encodeURIComponent(LAUNDRY_STORE_ID));
  const parsed: MachineTypesApiResponse = JSON.parse(text) as MachineTypesApiResponse;
  if (parsed.code !== 0 || !parsed.data || !parsed.data.items) {
    throw new Error('机器类型加载失败');
  }
  return parsed.data.items;
}

/**
 * 官方接口的机器列表只返回空闲设备；goodsPage 是下一页页码。
 */
export async function fetchLaundryMachines(typeId: string): Promise<LaundryMachine[]> {
  const all: LaundryMachine[] = [];
  const seen = new Set<string>();
  for (let page = 1; page <= 10; page++) {
    const text = await postForm('machineModel/near/machines',
      'shopId=' + encodeURIComponent(LAUNDRY_STORE_ID) +
        '&machineTypeId=' + encodeURIComponent(typeId) +
        '&pageSize=50&goodsPage=' + page);
    const parsed: MachineListApiResponse = JSON.parse(text) as MachineListApiResponse;
    if (parsed.code !== 0 || !parsed.data) {
      throw new Error('机器列表加载失败');
    }
    const items = parsed.data.items;
    if (!items || items.length === 0) {
      break;
    }
    for (let i = 0; i < items.length; i++) {
      const item = items[i];
      if (item.status === 1 && !seen.has(item.id)) {
        seen.add(item.id);
        all.push(item);
      }
    }
  }
  return all;
}

function machineArea(name: string): string {
  const letter = /([A-Za-z])区/.exec(name);
  if (letter) {
    return letter[1].toUpperCase() + '区';
  }
  const chinese = /([\u4e00-\u9fa5])区/.exec(name);
  if (chinese) {
    return chinese[1] + '区';
  }
  return '其他';
}

function areaRank(area: string): number {
  if (area.length === 2 && area.endsWith('区')) {
    const code = area.charCodeAt(0);
    if (code >= 65 && code <= 90) {
      return code - 65;
    }
  }
  return 100;
}

function machineNumber(name: string): number {
  const match = /(\d+)\s*号/.exec(name);
  if (match) {
    return Number(match[1]);
  }
  return 9999;
}

export function groupLaundryMachines(machines: LaundryMachine[]): LaundryMachineGroup[] {
  const groups: LaundryMachineGroup[] = [];
  for (let i = 0; i < machines.length; i++) {
    const machine = machines[i];
    const area = machineArea(machine.name);
    let group: LaundryMachineGroup | null = null;
    for (let j = 0; j < groups.length; j++) {
      if (groups[j].area === area) {
        group = groups[j];
        break;
      }
    }
    if (group === null) {
      group = { area: area, machines: [] };
      groups.push(group);
    }
    group.machines.push(machine);
  }
  groups.sort((left: LaundryMachineGroup, right: LaundryMachineGroup): number => {
    const rankDiff = areaRank(left.area) - areaRank(right.area);
    if (rankDiff !== 0) {
      return rankDiff;
    }
    return left.area.localeCompare(right.area);
  });
  for (let i = 0; i < groups.length; i++) {
    groups[i].machines.sort((left: LaundryMachine, right: LaundryMachine): number => {
      const numberDiff = machineNumber(left.name) - machineNumber(right.name);
      if (numberDiff !== 0) {
        return numberDiff;
      }
      return left.name.localeCompare(right.name);
    });
  }
  return groups;
}
