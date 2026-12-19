import requests,concurrent.futures
def get(f):
 r=requests.get('https://prices.azure.com/api/retail/prices',params={'$filter':"armRegionName eq 'belgiumcentral' and "+f}).json()['Items']
 for i in r:
  if i['type']=='Consumption' and ('E4 LRS Disk' in i['meterName'] or 'E1 LRS Disk' in i['meterName'] or 'IPv4' in i['meterName'] or 'Standard IPv4' in i['meterName'] or i['meterName']=='B2ats v2' or i['meterName']=='LRS Snapshots') and 'Windows' not in i['productName']:
   print(i['productName'],i['meterName'],i['retailPrice'],i['unitOfMeasure'])
with concurrent.futures.ThreadPoolExecutor(4) as pool:list(pool.map(get,["armSkuName eq 'Standard_B2ats_v2'","serviceName eq 'Virtual Network'","contains(productName,'Standard SSD Managed Disks')","contains(meterName,'LRS Snapshots')"]))
