package Box2D.Dynamics.Contacts
{
   import Box2D.Collision.Shapes.b2CircleShape;
   import Box2D.Collision.Shapes.b2PolygonShape;
   import Box2D.Collision.Shapes.b2Shape;
   import Box2D.Collision.b2Collision;
   import Box2D.Collision.b2ContactPoint;
   import Box2D.Collision.b2Manifold;
   import Box2D.Collision.b2ManifoldPoint;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.b2Settings;
   import Box2D.Dynamics.b2Body;
   import Box2D.Dynamics.b2ContactListener;
   
   public class b2PolyAndCircleContact extends b2Contact
   {
      
      private static const s_evalCP:b2ContactPoint = new b2ContactPoint();
      
      private var m_manifolds:Array = [new b2Manifold()];
      
      public var m_manifold:b2Manifold;
      
      private var m0:b2Manifold = new b2Manifold();
      
      public function b2PolyAndCircleContact(param1:b2Shape, param2:b2Shape)
      {
         super(param1,param2);
         this.m_manifold = this.m_manifolds[0];
         b2Settings.b2Assert(m_shape1.m_type == b2Shape.e_polygonShape);
         b2Settings.b2Assert(m_shape2.m_type == b2Shape.e_circleShape);
         this.m_manifold.pointCount = 0;
         var _loc3_:b2ManifoldPoint = this.m_manifold.points[0];
         _loc3_.normalImpulse = 0;
         _loc3_.tangentImpulse = 0;
      }
      
      public static function Create(param1:b2Shape, param2:b2Shape, param3:*) : b2Contact
      {
         return new b2PolyAndCircleContact(param1,param2);
      }
      
      public static function Destroy(param1:b2Contact, param2:*) : void
      {
      }
      
      override public function Evaluate(param1:b2ContactListener) : void
      {
         var _loc13_:b2ContactPoint = null;
         var _loc2_:int = 0;
         var _loc3_:b2Vec2 = null;
         var _loc4_:b2Vec2 = null;
         var _loc5_:b2ManifoldPoint = null;
         var _loc6_:b2ManifoldPoint = null;
         var _loc7_:Boolean = false;
         var _loc8_:uint = 0;
         var _loc9_:int = 0;
         var _loc10_:b2Body = m_shape1.m_body;
         var _loc11_:b2Body = m_shape2.m_body;
         this.m0.Set(this.m_manifold);
         b2Collision.b2CollidePolygonAndCircle(this.m_manifold,m_shape1 as b2PolygonShape,_loc10_.m_xf,m_shape2 as b2CircleShape,_loc11_.m_xf);
         var _loc12_:Array = [false,false];
         _loc13_ = s_evalCP;
         _loc13_.shape1 = m_shape1;
         _loc13_.shape2 = m_shape2;
         _loc13_.friction = m_friction;
         _loc13_.restitution = m_restitution;
         if(this.m_manifold.pointCount > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < this.m_manifold.pointCount)
            {
               _loc6_ = this.m_manifold.points[_loc2_];
               _loc6_.normalImpulse = 0;
               _loc6_.tangentImpulse = 0;
               _loc7_ = false;
               _loc8_ = _loc6_.id._key;
               _loc9_ = 0;
               while(_loc9_ < this.m0.pointCount)
               {
                  if(_loc12_[_loc9_] != true)
                  {
                     _loc5_ = this.m0.points[_loc9_];
                     if(_loc5_.id._key == _loc8_)
                     {
                        _loc12_[_loc9_] = true;
                        _loc6_.normalImpulse = _loc5_.normalImpulse;
                        _loc6_.tangentImpulse = _loc5_.tangentImpulse;
                        _loc7_ = true;
                        if(param1 != null)
                        {
                           _loc13_.position = _loc10_.GetWorldPoint(_loc6_.localPoint1);
                           _loc3_ = _loc10_.GetLinearVelocityFromLocalPoint(_loc6_.localPoint1);
                           _loc4_ = _loc11_.GetLinearVelocityFromLocalPoint(_loc6_.localPoint2);
                           _loc13_.velocity.Set(_loc4_.x - _loc3_.x,_loc4_.y - _loc3_.y);
                           _loc13_.normal.SetV(this.m_manifold.normal);
                           _loc13_.separation = _loc6_.separation;
                           _loc13_.id.key = _loc8_;
                           param1.Persist(_loc13_);
                        }
                        break;
                     }
                  }
                  _loc9_++;
               }
               if(_loc7_ == false && param1 != null)
               {
                  _loc13_.position = _loc10_.GetWorldPoint(_loc6_.localPoint1);
                  _loc3_ = _loc10_.GetLinearVelocityFromLocalPoint(_loc6_.localPoint1);
                  _loc4_ = _loc11_.GetLinearVelocityFromLocalPoint(_loc6_.localPoint2);
                  _loc13_.velocity.Set(_loc4_.x - _loc3_.x,_loc4_.y - _loc3_.y);
                  _loc13_.normal.SetV(this.m_manifold.normal);
                  _loc13_.separation = _loc6_.separation;
                  _loc13_.id.key = _loc8_;
                  param1.Add(_loc13_);
               }
               _loc2_++;
            }
            m_manifoldCount = 1;
         }
         else
         {
            m_manifoldCount = 0;
         }
         if(param1 == null)
         {
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < this.m0.pointCount)
         {
            if(!_loc12_[_loc2_])
            {
               _loc5_ = this.m0.points[_loc2_];
               _loc13_.position = _loc10_.GetWorldPoint(_loc5_.localPoint1);
               _loc3_ = _loc10_.GetLinearVelocityFromLocalPoint(_loc5_.localPoint1);
               _loc4_ = _loc11_.GetLinearVelocityFromLocalPoint(_loc5_.localPoint2);
               _loc13_.velocity.Set(_loc4_.x - _loc3_.x,_loc4_.y - _loc3_.y);
               _loc13_.normal.SetV(this.m0.normal);
               _loc13_.separation = _loc5_.separation;
               _loc13_.id.key = _loc5_.id._key;
               param1.Remove(_loc13_);
            }
            _loc2_++;
         }
      }
      
      override public function GetManifolds() : Array
      {
         return this.m_manifolds;
      }
   }
}

