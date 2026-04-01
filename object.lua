
---@class Object
Object = {}
---让查找去 Object 表中查找
Object.__index = Object


---空函数，让子类实现
function Object:new()
end

---新建一个对象
function Object:__call(...)
  local obj = setmetatable({}, self)
  obj:new(...)
  return obj
end


--- 扩展一个类
function Object:extend()
  local cls = {}
  for k, v in pairs(self) do
    if k:find("__") == 1 then
      cls[k] = v
    end
  end
  cls.__index = cls
  cls.super = self
  setmetatable(cls, self)
  return cls
end


--- Mixin 一个或多个类，多继承
function Object:implement(...)
  for _, cls in pairs({...}) do
    for k, v in pairs(cls) do
      if self[k] == nil and type(v) == "function" then
        self[k] = v
      end
    end
  end
end


---判断一个对象是否是某个类的实例，或者某个类的子类的实例
function Object:is(T)
  local mt = getmetatable(self)
  while mt do
    if mt == T then
      return true
    end
    mt = getmetatable(mt)
  end
  return false
end


function Object:__tostring()
  return "Object"
end

