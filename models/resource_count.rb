class ResourceCount
  include Mongoid::Document
  field :value

  def self.counts
    counts = Hash.new(0)
    ResourceCount.all.each_with_object(counts) do |resource_count,counts|
      counts[resource_count.id] = resource_count.value['count']
    end
  end

  # Counts resources by the first letter of their name and stores the counts
  # in the resource_counts collection, one document per letter:
  # { _id: 'A', value: { count: 12 } }
  def self.refresh!
    pipeline = [
      { '$group' => { '_id' => { '$toUpper' => { '$substrCP' => ['$name', 0, 1] } }, 'count' => { '$sum' => 1 } } },
      { '$project' => { 'value' => { 'count' => '$count' } } },
      { '$out' => 'resource_counts' }
    ]
    Resource.collection.aggregate(pipeline).to_a
  end
end
