# Computes how many resources start with each letter A-Z, used to drive the
# alphabetical catalog pager. The legacy implementation stored results in a
# separate `resource_counts` collection via a JS map/reduce job refreshed on
# every Resource create; this is replaced by an on-demand aggregation pipeline.
class ResourceCount
  def self.counts
    counts = Hash.new(0)
    pipeline = [
      {
        '$group' => {
          '_id' => { '$toUpper' => { '$substrCP' => ['$name', 0, 1] } },
          'count' => { '$sum' => 1 }
        }
      }
    ]
    Resource.collection.aggregate(pipeline).each do |doc|
      counts[doc['_id']] = doc['count']
    end
    counts
  end
end
