const String getAllCategoriesQuery = r'''
query GetAllCategories {
  getAllCategories {
    id
    name
    slug
    description
    image
    isActive
    parent {
      id
      name
      slug
    }
    metadata {
      itemCount
    }
    createdAt
    updatedAt
  }
}
''';

const String getAllServicesQuery = r'''
query GetAllServices {
  getAllServices {
    id
    name
    code
    description
    duration
    serviceRunTime
    days
    months
    years
    image
    isActive
    category {
      id
      name
    }
    metadata {
      createdBy {
        username
      }
    }
    createdAt
    updatedAt
  }
}
''';
